require "test_helper"

class SignInFlowTest < ActionDispatch::IntegrationTest
  test "home requires sign in" do
    get root_path
    assert_redirected_to new_user_session_path
  end

  test "known email gets a magic link and lands on check email" do
    assert_emails 1 do
      post user_session_path, params: { user: { email: users(:demo).email } }
    end
    assert_redirected_to users_check_email_path
  end

  test "the emailed link signs the user in" do
    post user_session_path, params: { user: { email: users(:demo).email } }
    link = ActionMailer::Base.deliveries.last.body.encoded[%r{http://\S+magic_link\S+?(?=")}]
    get CGI.unescapeHTML(link).sub("http://example.com", "")
    follow_redirect!
    assert_response :success
    assert_match users(:demo).email, response.body
  end

  test "sign out" do
    sign_in users(:demo)
    delete destroy_user_session_path
    assert_redirected_to new_user_session_path
  end
end
