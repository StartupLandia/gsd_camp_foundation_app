require "test_helper"
require "open3"

# A fresh .env (from seed/.env.seed) has blank lines like `SECRET_KEY_BASE=`.
# Docker passes them in as empty strings; the app must still boot.
class BlankEnvBootTest < ActiveSupport::TestCase
  test "development boots with a blank SECRET_KEY_BASE" do
    out, status = Open3.capture2e(
      { "RAILS_ENV" => "development", "SECRET_KEY_BASE" => "" },
      "bin/rails", "runner", "puts Rails.application.secret_key_base.present?"
    )
    assert status.success?, out
    assert_equal "true", out.lines.last.strip
  end
end
