require "json"
require "net/http"
require "open3"

# Is this camp ready to build, and ready to deploy? Plain Ruby, no Rails boot,
# so `bin/camp-status` stays fast. Reports outcomes only: never prints a value from .env.
class CampStatus
  Check = Struct.new(:group, :label, :ok, :required, :hint, keyword_init: true) do
    def ok? = ok
  end

  OWNER_VARS = %w[OWNER_NAME OWNER_EMAIL].freeze
  MAILGUN_VARS = %w[MAILGUN_API_KEY MAILGUN_DOMAIN MAIL_FROM].freeze
  DEPLOY_VARS = (MAILGUN_VARS + %w[SECRET_KEY_BASE]).freeze
  # The open-source template every owner starts from. Owners push to their own repo, never here.
  TEMPLATE_REPO = "StartupLandia/gsd_camp_foundation_app".freeze

  SHELL = lambda do |cmd|
    out, status = Open3.capture2e(cmd)
    [ out, status.success? ]
  rescue SystemCallError
    [ "", false ]
  end

  # Read-only: asks Mailgun about the domain. Sends no email.
  MAILGUN = lambda do |key, domain|
    uri = URI("https://api.mailgun.net/v3/domains/#{domain}")
    request = Net::HTTP::Get.new(uri)
    request.basic_auth("api", key)
    Net::HTTP.start(uri.host, uri.port, use_ssl: true, open_timeout: 5, read_timeout: 5) do |http|
      http.request(request).is_a?(Net::HTTPSuccess)
    end
  rescue StandardError
    false
  end

  def initialize(env_file:, shell: SHELL, mailgun: MAILGUN)
    @env = parse(env_file)
    @shell = shell
    @mailgun = mailgun
  end

  def checks
    @checks ||= [
      tools_check,
      claude_check,
      owner_check,
      mailgun_check,
      railway_check,
      deploy_env_check,
      honeybadger_check,
      github_check,
      private_repo_check
    ]
  end

  def required_failures?
    checks.any? { |c| c.required && !c.ok? }
  end

  def missing_owner_vars = missing(OWNER_VARS)

  def report
    lines = []
    { build: "Build: ready to build", deploy: "Deploy: ready to ship" }.each do |group, title|
      lines << title
      checks.select { |c| c.group == group }.each do |c|
        lines << "  #{icon(c)} #{c.label}"
        lines << "     #{c.hint}" if !c.ok? && c.hint
      end
      lines << ""
    end
    lines << "Ask Claude to help with anything marked ❌ (run /camp-status in Claude)." if required_failures?
    lines.join("\n")
  end

  # Shown every time you enter the camp: every check, one line each, icon first.
  def brief
    lines = [ "Camp setup" ] + checks.map { |c| "  #{icon(c)} #{c.label}" } + [ "" ]
    lines << (required_failures? ? "Fix ❌ with Claude: ./camp claude, then /camp-status." : "✅ Camp ready.")
    lines.join("\n")
  end

  private

  def parse(path)
    return {} unless File.exist?(path)
    File.readlines(path).each_with_object({}) do |line, env|
      next if line.strip.start_with?("#") || !line.include?("=")
      name, value = line.split("=", 2)
      env[name.strip] = value.strip.delete_prefix('"').delete_suffix('"')
    end
  end

  def icon(c) = c.ok? ? "✅" : (c.required ? "❌" : "⚪")

  def set?(name) = !@env[name].to_s.empty?

  def missing(names) = names.reject { |n| set?(n) }

  def run(cmd) = @shell.call(cmd)

  def check(group, label, ok, required: true, hint: nil)
    Check.new(group: group, label: label, ok: ok, required: required, hint: hint)
  end

  def tools_check
    _, gems_ok = run("bundle check")
    migrations, db_ok = run("bin/rails db:migrate:status")
    pending = migrations.lines.any? { |l| l.strip.start_with?("down") }
    hint =
      if !gems_ok then "Gems are missing. Ask Claude to run bundle install."
      elsif !db_ok then "Can't reach the database. Is the camp running (./camp)?"
      elsif pending then "Database changes are waiting. Ask Claude to run the migrations."
      end
    check(:build, "Tools ready", gems_ok && db_ok && !pending, hint: hint)
  end

  def claude_check
    out, = run("claude auth status")
    logged_in = (JSON.parse(out)["loggedIn"] rescue false)
    check(:build, "Claude Code authenticated", logged_in == true, hint: "Run claude, then /login.")
  end

  def owner_check
    gaps = missing_owner_vars
    check(:build, "Your name and email set", gaps.empty?,
          hint: "Ask Claude to set them up. Your email is how you sign in, and it's stamped on your work.")
  end

  def mailgun_check
    gaps = missing(MAILGUN_VARS)
    ok = gaps.empty? && @mailgun.call(@env["MAILGUN_API_KEY"], @env["MAILGUN_DOMAIN"])
    hint = gaps.any? ? "Set #{gaps.join(", ")} in .env." : "Mailgun rejected the key or domain in .env. Check them in your Mailgun dashboard."
    check(:build, "Email sending works (Mailgun)", ok, hint: hint)
  end

  def railway_check
    _, ok = run("railway whoami")
    check(:deploy, "Railway authenticated", ok, hint: "Run ./camp connect railway. Claude takes it from there.")
  end

  def deploy_env_check
    gaps = missing(DEPLOY_VARS)
    hint = "Not set in .env: #{gaps.join(", ")}."
    hint += " Run ./camp once to generate SECRET_KEY_BASE." if gaps.include?("SECRET_KEY_BASE")
    check(:deploy, "Required env vars set", gaps.empty?, hint: hint)
  end

  def honeybadger_check
    check(:deploy, "Honeybadger (optional)", set?("HONEYBADGER_API_KEY"), required: false,
          hint: "Set HONEYBADGER_API_KEY in .env to see production errors.")
  end

  # Saving your code means pushing to origin, so: logged in, and allowed to write to origin.
  # The template is only the master builder's (admin) to push to; an owner's copy needs its own repo.
  def github_check
    _, logged_in = run("gh auth status")
    repo, permission, has_origin = origin_repo.values_at(:repo, :permission, :found)
    can_write =
      if !has_origin then false
      elsif repo == TEMPLATE_REPO then permission == "ADMIN"
      else %w[ADMIN MAINTAIN WRITE].include?(permission)
      end
    hint =
      if !logged_in then "Run ./camp connect github."
      elsif !can_write then "This copy points at a GitHub repo that isn't yours. Ask Claude to create your own repo and switch to it."
      end
    check(:deploy, "GitHub authenticated, can push", logged_in && can_write, hint: hint)
  end

  # New copies start public (a Mac with no GitHub login can only clone public repos).
  # Going private is also the moment to ask: is a developer checking this before it meets the internet?
  # The template itself is meant to be public.
  def private_repo_check
    repo, visibility, found = origin_repo.values_at(:repo, :visibility, :found)
    ok = found && (repo == TEMPLATE_REPO || visibility == "PRIVATE")
    check(:deploy, "GitHub repo is private", ok,
          hint: "Anyone can read your code right now. Ask Claude to make it private, and have a developer check your deploy, backups and secrets before real users arrive.")
  end

  def origin_repo
    @origin_repo ||= begin
      out, found = run(%(gh repo view --json nameWithOwner,viewerPermission,visibility --jq '.nameWithOwner + " " + .viewerPermission + " " + .visibility'))
      repo, permission, visibility = out.split
      { repo: repo, permission: permission, visibility: visibility, found: found }
    end
  end
end
