require "test_helper"

class TimeZonesControllerTest < ActionDispatch::IntegrationTest
  test "should get edit when signed in" do
    sign_in_as users(:one)
    get edit_time_zone_url
    assert_response :success
  end

  test "edit redirects a signed-out visitor to sign in" do
    get edit_time_zone_url
    assert_redirected_to new_session_url
  end

  test "update redirects a signed-out visitor to sign in and changes nothing" do
    patch time_zone_url, params: { user: { time_zone: "Eastern Time (US & Canada)" } }
    assert_redirected_to new_session_url
    assert_equal "Pacific Time (US & Canada)", users(:one).reload.time_zone
  end

  test "should update the time zone, redirect to the root path, and set a notice" do
    sign_in_as users(:one)
    patch time_zone_url, params: { user: { time_zone: "Eastern Time (US & Canada)" } }
    assert_redirected_to root_url
    assert_equal "Time zone updated.", flash[:notice]
    assert_equal "Eastern Time (US & Canada)", users(:one).reload.time_zone
  end

  test "should not save an unrecognized time zone" do
    sign_in_as users(:one)
    patch time_zone_url, params: { user: { time_zone: "Mars/Olympus" } }
    assert_response :unprocessable_entity
    assert_equal "Pacific Time (US & Canada)", users(:one).reload.time_zone
  end

  test "should ignore an email address sent with the time zone" do
    sign_in_as users(:one)
    original_email = users(:one).email_address
    patch time_zone_url, params: { user: { time_zone: "Eastern Time (US & Canada)", email_address: "hacker@example.com" } }
    assert_equal original_email, users(:one).reload.email_address
  end
end
