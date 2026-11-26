require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "needs no password" do
    assert User.new(email: "new@example.com").valid?
  end

  test "requires a unique email" do
    assert_not User.new(email: users(:demo).email).valid?
  end

  test "keeps an explicit remember token" do
    user = users(:demo)
    token = user.rememberable_value
    assert token.present?
    assert_equal token, user.reload.remember_token
  end
end
