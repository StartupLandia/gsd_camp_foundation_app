require "test_helper"
require "open3"
require "tempfile"

# bin/camp-fill-secret fills a blank SECRET_KEY_BASE in .env, silently, and never replaces a real one.
class CampFillSecretTest < ActiveSupport::TestCase
  SCRIPT = Rails.root.join("bin/camp-fill-secret").to_s

  def run_on(contents)
    file = Tempfile.new("env")
    file.write(contents)
    file.close
    out, status = Open3.capture2e(SCRIPT, file.path)
    [ File.read(file.path), out, status ]
  end

  def secret_in(env) = env[/^SECRET_KEY_BASE=(.*)$/, 1]

  test "blank value gets a long random secret, printed nowhere" do
    env, out, status = run_on("APP_PORT=3000\nSECRET_KEY_BASE=\nHONEYBADGER_API_KEY=\n")
    assert status.success?, out
    assert_match(/\A\h{128}\z/, secret_in(env))
    assert_not_includes out, secret_in(env)
    assert_includes env, "APP_PORT=3000\n"
    assert_includes env, "HONEYBADGER_API_KEY=\n"
  end

  test "an existing secret is never replaced" do
    env, _, status = run_on("SECRET_KEY_BASE=keepme\n")
    assert status.success?
    assert_equal "keepme", secret_in(env)
  end

  test "a missing line is added" do
    env, _, status = run_on("APP_PORT=3000\n")
    assert status.success?
    assert_match(/\A\h{128}\z/, secret_in(env))
  end

  test "two runs give a stable secret" do
    file = Tempfile.new("env")
    file.write("SECRET_KEY_BASE=\n")
    file.close
    2.times { Open3.capture2e(SCRIPT, file.path) }
    assert_equal 1, File.read(file.path).scan(/^SECRET_KEY_BASE=/).count
  end
end
