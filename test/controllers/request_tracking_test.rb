require "test_helper"

class RequestTrackingTest < ActionDispatch::IntegrationTest
  # Ahoy drops bot traffic, and the test client has no user agent, so send a real browser one.
  BROWSER = { "User-Agent" => "Mozilla/5.0 (Macintosh; Intel Mac OS X 14_0) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.0 Safari/605.1.15" }.freeze

  test "a signed-in request records one controller#action event" do
    sign_in users(:demo)
    assert_difference -> { Ahoy::Event.count }, 1 do
      get root_path, headers: BROWSER
    end
    event = Ahoy::Event.last
    assert_equal "home#index", event.name
    assert_equal users(:demo), event.user
  end

  test "anonymous requests are not tracked" do
    assert_no_difference -> { Ahoy::Event.count } do
      get new_user_session_path, headers: BROWSER
    end
  end

  test "prefetch requests are not tracked" do
    sign_in users(:demo)
    assert_no_difference -> { Ahoy::Event.count } do
      get root_path, headers: BROWSER.merge("X-Sec-Purpose" => "prefetch")
    end
  end
end
