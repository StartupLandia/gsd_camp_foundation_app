require "test_helper"
require_relative "../../lib/camp_status"

class CampStatusTest < ActiveSupport::TestCase
  FULL_ENV = <<~ENV
    OWNER_NAME=Pat Example
    OWNER_EMAIL=pat@example.com
    MAILGUN_API_KEY=key-fake
    MAILGUN_DOMAIN=sandbox.example.org
    MAIL_FROM=no-reply@example.com
    SECRET_KEY_BASE=abc123
    HONEYBADGER_API_KEY=hb-fake
  ENV

  # Every command succeeds unless listed in `failing`.
  # Claude reports logged in unless `outputs` overrides it.
  def shell(failing: [], outputs: {})
    outputs = { "claude auth status" => '{"loggedIn": true}', "gh repo view" => "pat-example/my-app WRITE PRIVATE" }.merge(outputs)
    ->(cmd) {
      key = outputs.keys.find { |k| cmd.start_with?(k) }
      out = key ? outputs[key] : ""
      [ out, failing.none? { |f| cmd.start_with?(f) } ]
    }
  end

  def status(env: FULL_ENV, shell: self.shell, mailgun: ->(_key, _domain) { true })
    file = Tempfile.new("env")
    file.write(env)
    file.close
    CampStatus.new(env_file: file.path, shell: shell, mailgun: mailgun)
  end

  def check(status, label)
    status.checks.find { |c| c.label == label } or flunk "no check named #{label.inspect}"
  end

  test "everything configured: all checks pass, nothing required missing" do
    s = status
    assert s.checks.all?(&:ok?), s.report
    assert_not s.required_failures?
  end

  test "checks are grouped into build and deploy" do
    groups = status.checks.map(&:group).uniq
    assert_equal [ :build, :deploy ], groups
  end

  test "missing owner email fails the owner check and is a required failure" do
    s = status(env: FULL_ENV.sub("OWNER_EMAIL=pat@example.com", "OWNER_EMAIL="))
    assert_not check(s, "Your name and email set").ok?
    assert s.required_failures?
  end

  test "missing env file counts as nothing set" do
    s = CampStatus.new(env_file: "/nonexistent/.env", shell: shell, mailgun: ->(*) { true })
    assert_not check(s, "Your name and email set").ok?
    assert_not check(s, "Required env vars set").ok?
  end

  test "mailgun keys set but rejected by Mailgun fails email sending" do
    s = status(mailgun: ->(_key, _domain) { false })
    assert_not check(s, "Email sending works (Mailgun)").ok?
    assert s.required_failures?
  end

  test "mailgun keys blank skips the live call and fails" do
    called = false
    s = status(env: FULL_ENV.sub("MAILGUN_API_KEY=key-fake", "MAILGUN_API_KEY="),
               mailgun: ->(*) { called = true })
    assert_not check(s, "Email sending works (Mailgun)").ok?
    assert_not called
  end

  test "missing SECRET_KEY_BASE fails required env vars and names the var, never a value" do
    s = status(env: FULL_ENV.sub("SECRET_KEY_BASE=abc123", "SECRET_KEY_BASE="))
    c = check(s, "Required env vars set")
    assert_not c.ok?
    assert_includes c.hint, "SECRET_KEY_BASE"
  end

  test "report never contains secret values" do
    report = status.report
    %w[key-fake abc123 hb-fake].each { |secret| assert_not_includes report, secret }
  end

  test "railway not logged in is a required failure" do
    s = status(shell: shell(failing: [ "railway whoami" ]))
    assert_not check(s, "Railway authenticated").ok?
    assert s.required_failures?
  end

  test "claude not logged in fails" do
    s = status(shell: shell(outputs: { "claude auth status" => '{"loggedIn": false}' }))
    assert_not check(s, "Claude Code authenticated").ok?
  end

  test "honeybadger is recommended: failing it is not a required failure" do
    s = status(env: FULL_ENV.sub("HONEYBADGER_API_KEY=hb-fake", "HONEYBADGER_API_KEY="))
    assert_not check(s, "Honeybadger (optional)").ok?
    assert_not s.required_failures?
  end

  test "github: logged in with write access to origin passes" do
    assert check(status, "GitHub authenticated, can push").ok?
  end

  test "github: not logged in is a required failure" do
    s = status(shell: shell(failing: [ "gh auth status" ]))
    assert_not check(s, "GitHub authenticated, can push").ok?
    assert s.required_failures?
  end

  test "github: origin is someone else's repo (read only) fails and says to make your own" do
    s = status(shell: shell(outputs: { "gh repo view" => "someone-else/their-app READ" }))
    c = check(s, "GitHub authenticated, can push")
    assert_not c.ok?
    assert_match(/your own/i, c.hint)
  end

  test "github: an owner with write access to the template still fails, so their app never pushes into it" do
    s = status(shell: shell(outputs: { "gh repo view" => "#{CampStatus::TEMPLATE_REPO} WRITE" }))
    c = check(s, "GitHub authenticated, can push")
    assert_not c.ok?
    assert_match(/your own/i, c.hint)
  end

  test "github: the master builder (admin on the template) passes" do
    s = status(shell: shell(outputs: { "gh repo view" => "#{CampStatus::TEMPLATE_REPO} ADMIN" }))
    assert check(s, "GitHub authenticated, can push").ok?
  end

  test "github: no origin at all fails" do
    s = status(shell: shell(failing: [ "gh repo view" ]))
    assert_not check(s, "GitHub authenticated, can push").ok?
  end

  test "github: a public app repo fails the private check, with a developer-in-the-loop nudge" do
    s = status(shell: shell(outputs: { "gh repo view" => "pat-example/my-app WRITE PUBLIC" }))
    c = check(s, "GitHub repo is private")
    assert_not c.ok?
    assert c.required
    assert_match(/developer/i, c.hint)
  end

  test "github: the template itself is meant to be public and passes the private check" do
    s = status(shell: shell(outputs: { "gh repo view" => "#{CampStatus::TEMPLATE_REPO} ADMIN PUBLIC" }))
    assert check(s, "GitHub repo is private").ok?
  end

  test "github: no origin fails the private check" do
    s = status(shell: shell(failing: [ "gh repo view" ]))
    assert_not check(s, "GitHub repo is private").ok?
  end

  test "tools check fails when gems are missing" do
    s = status(shell: shell(failing: [ "bundle check" ]))
    assert_not check(s, "Tools ready").ok?
  end

  test "tools check fails when migrations are pending" do
    s = status(shell: shell(outputs: { "bin/rails db:migrate:status" => " down    20260101000000  Create things" }))
    assert_not check(s, "Tools ready").ok?
  end

  test "brief is a table: one line per check, icon first" do
    s = status(shell: shell(failing: [ "railway whoami" ]))
    lines = s.brief.lines.map(&:strip)
    assert_includes lines, "✅ Claude Code authenticated"
    assert_includes lines, "❌ Railway authenticated"
    assert_includes lines, "✅ GitHub authenticated, can push"
  end

  test "brief: missing required items point to /camp-status" do
    s = status(shell: shell(failing: [ "railway whoami" ]))
    assert_match(%r{/camp-status}, s.brief)
    assert_no_match(/Camp ready/, s.brief)
  end

test "missing_owner_vars lists blank owner vars" do
  assert_empty status.missing_owner_vars
  s = status(env: FULL_ENV.sub("OWNER_NAME=Pat Example", "OWNER_NAME="))
  assert_equal [ "OWNER_NAME" ], s.missing_owner_vars
end

  test "brief: optional items missing show a white circle and the camp is still ready" do
    s = status(env: FULL_ENV.sub("HONEYBADGER_API_KEY=hb-fake", "HONEYBADGER_API_KEY="))
    assert_includes s.brief.lines.map(&:strip), "⚪ Honeybadger (optional)"
    assert_match(/Camp ready/, s.brief)
  end

  test "brief when everything is ready" do
    assert_match(/ready/i, status.brief)
  end
end
