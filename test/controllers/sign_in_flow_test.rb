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

  test "new email creates an account and gets a magic link" do
    assert_difference "User.count", 1 do
      assert_emails 1 do
        post user_session_path, params: { user: { email: "new.camper@example.com" } }
      end
    end
    assert_redirected_to users_check_email_path
  end

  test "known email in different case and spacing does not create a duplicate" do
    assert_no_difference "User.count" do
      assert_emails 1 do
        post user_session_path, params: { user: { email: "  DEMO@Example.com " } }
      end
    end
  end

  test "invalid email creates nothing and sends nothing" do
    assert_no_difference "User.count" do
      assert_no_emails do
        post user_session_path, params: { user: { email: "not-an-email" } }
      end
    end
    assert_response :unprocessable_entity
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
