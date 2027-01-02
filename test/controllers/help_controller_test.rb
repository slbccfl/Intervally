require "test_helper"

class HelpControllerTest < ActionDispatch::IntegrationTest
  test "signed-out visitor can read the help page" do
    get help_path

    assert_response :success
    assert_select "h2", "How urgency works"
    assert_select "a[href=?]", root_path
    assert_select "nav[data-turbo=?]", "false"
  end

  test "signed-in user can read the help page" do
    sign_in_as users(:one)

    get help_path

    assert_response :success
    assert_select "h2", "How urgency works"
  end

  test "header links to the help page when signed out" do
    get new_session_path

    assert_select "a[href=?]", help_path
  end
end
