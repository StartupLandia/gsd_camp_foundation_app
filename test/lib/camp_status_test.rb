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
    outputs = { "claude auth status" => '{"loggedIn": true}', "gh repo view" => "WRITE" }.merge(outputs)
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
    assert_not check(s, "Your name and email").ok?
    assert s.required_failures?
  end

  test "missing env file counts as nothing set" do
    s = CampStatus.new(env_file: "/nonexistent/.env", shell: shell, mailgun: ->(*) { true })
    assert_not check(s, "Your name and email").ok?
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
    assert_not check(s, "Railway CLI logged in").ok?
    assert s.required_failures?
  end

  test "claude not logged in fails" do
    s = status(shell: shell(outputs: { "claude auth status" => '{"loggedIn": false}' }))
    assert_not check(s, "Claude Code logged in").ok?
  end

  test "honeybadger is recommended: failing it is not a required failure" do
    s = status(env: FULL_ENV.sub("HONEYBADGER_API_KEY=hb-fake", "HONEYBADGER_API_KEY="))
    assert_not check(s, "Honeybadger (recommended)").ok?
    assert_not s.required_failures?
  end

  test "github: logged in with write access to origin passes" do
    assert check(status, "GitHub: can save your code").ok?
  end

  test "github: not logged in is a required failure" do
    s = status(shell: shell(failing: [ "gh auth status" ]))
    assert_not check(s, "GitHub: can save your code").ok?
    assert s.required_failures?
  end

  test "github: origin is someone else's repo (read only) fails and says to make your own" do
    s = status(shell: shell(outputs: { "gh repo view" => "READ" }))
    c = check(s, "GitHub: can save your code")
    assert_not c.ok?
    assert_match(/your own/i, c.hint)
  end

  test "github: no origin at all fails" do
    s = status(shell: shell(failing: [ "gh repo view" ]))
    assert_not check(s, "GitHub: can save your code").ok?
  end

  test "tools check fails when gems are missing" do
    s = status(shell: shell(failing: [ "bundle check" ]))
    assert_not check(s, "Tools ready").ok?
  end

  test "tools check fails when migrations are pending" do
    s = status(shell: shell(outputs: { "bin/rails db:migrate:status" => " down    20260101000000  Create things" }))
    assert_not check(s, "Tools ready").ok?
  end

  test "brief is one line naming what isn't set up yet" do
    s = status(env: FULL_ENV.sub("MAILGUN_API_KEY=key-fake", "MAILGUN_API_KEY="),
               shell: shell(failing: [ "railway whoami" ]))
    assert_equal 1, s.brief.lines.count
    assert_match(/Email sending/, s.brief)
    assert_match(/Railway/, s.brief)
  end

test "missing_owner_vars lists blank owner vars" do
  assert_empty status.missing_owner_vars
  s = status(env: FULL_ENV.sub("OWNER_NAME=Pat Example", "OWNER_NAME="))
  assert_equal [ "OWNER_NAME" ], s.missing_owner_vars
end

  test "brief: only recommended items missing still reads ready, lists them as optional" do
    s = status(env: FULL_ENV.sub("HONEYBADGER_API_KEY=hb-fake", "HONEYBADGER_API_KEY="))
    assert s.brief.start_with?("✅")
    assert_no_match(/⚠️/, s.brief)
    assert_match(/Optional: Honeybadger/, s.brief)
  end

  test "brief: required gaps warn, recommended gaps stay optional" do
    s = status(env: FULL_ENV.sub("HONEYBADGER_API_KEY=hb-fake", "HONEYBADGER_API_KEY="),
               shell: shell(failing: [ "railway whoami" ]))
    assert_equal 1, s.brief.lines.count
    assert_match(/⚠️  Not set up yet: Railway CLI logged in\./, s.brief)
    assert_match(/Optional: Honeybadger/, s.brief)
  end

  test "brief when everything is ready" do
    assert_match(/ready/i, status.brief)
  end
end
