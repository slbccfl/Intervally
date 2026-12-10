require "test_helper"

class SignUpsControllerTest < ActionDispatch::IntegrationTest
  test "should get new while signed out" do
    get new_sign_up_url
    assert_response :success
  end

  test "should create a user and a session, then redirect to the root path" do
    assert_difference [ "User.count", "Session.count" ], 1 do
      post sign_up_url, params: { user: valid_params }
    end
    assert_redirected_to root_url
  end

  test "should save the chosen time zone" do
    post sign_up_url, params: { user: valid_params(time_zone: "Eastern Time (US & Canada)") }
    assert_equal "Eastern Time (US & Canada)", User.find_by!(email_address: "new@example.com").time_zone
  end

  test "a new account lands on its own Default board" do
    post sign_up_url, params: { user: valid_params }
    follow_redirect!
    follow_redirect!
    assert_response :success
    assert_equal User.find_by!(email_address: "new@example.com").boards.find_by!(is_default: true), assigns(:board)
  end

  test "should not create a user when the password confirmation does not match" do
    assert_no_difference "User.count" do
      post sign_up_url, params: { user: valid_params(password_confirmation: "different123") }
    end
    assert_response :unprocessable_entity
  end

  test "should not create a user with an email address already in use" do
    assert_no_difference "User.count" do
      post sign_up_url, params: { user: valid_params(email_address: users(:one).email_address) }
    end
    assert_response :unprocessable_entity
  end

  test "should not create a user with an unrecognized time zone" do
    assert_no_difference "User.count" do
      post sign_up_url, params: { user: valid_params(time_zone: "Mars/Olympus") }
    end
    assert_response :unprocessable_entity
  end

  private
    def valid_params(**overrides)
      { email_address: "new@example.com", password: "password123", password_confirmation: "password123", time_zone: "Pacific Time (US & Canada)" }.merge(overrides)
    end
end
