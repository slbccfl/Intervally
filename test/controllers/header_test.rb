require "test_helper"

class HeaderTest < ActionDispatch::IntegrationTest
  test "shows the signed-in email address and a sign-out form" do
    sign_in_as users(:one)
    get board_url(boards(:default))
    assert_response :success
    assert_includes response.body, users(:one).email_address
    assert_select "form[action=?] input[name=_method][value=delete]", session_path
  end

  test "shows no sign-out form on the sign-in page" do
    get new_session_url
    assert_response :success
    assert_select "input[name=_method][value=delete]", count: 0
  end

  test "health check responds without signing in" do
    get rails_health_check_url
    assert_response :success
  end
end
