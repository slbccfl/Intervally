require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "downcases and strips email_address" do
    user = User.new(email_address: " DOWNCASED@EXAMPLE.COM ")
    assert_equal("downcased@example.com", user.email_address)
  end

  test "is valid with an email, a password, and a recognized time zone" do
    assert build_user.valid?
  end

  test "requires an email address" do
    user = build_user(email_address: "")
    assert_not user.valid?
    assert_includes user.errors[:email_address], "can't be blank"
  end

  test "rejects an email address already in use, regardless of case" do
    user = build_user(email_address: users(:one).email_address.upcase)
    assert_not user.valid?
    assert_includes user.errors[:email_address], "has already been taken"
  end

  test "rejects a malformed email address" do
    user = build_user(email_address: "not-an-email")
    assert_not user.valid?
    assert_includes user.errors[:email_address], "is invalid"
  end

  test "requires a password on creation" do
    user = build_user(password: nil)
    assert_not user.valid?
    assert_includes user.errors[:password], "can't be blank"
  end

  test "rejects a password shorter than 8 characters" do
    user = build_user(password: "short")
    assert_not user.valid?
    assert_includes user.errors[:password], "is too short (minimum is 8 characters)"
  end

  test "accepts a password of exactly 8 characters" do
    assert build_user(password: "12345678").valid?
  end

  test "requires a time zone" do
    user = build_user(time_zone: "")
    assert_not user.valid?
    assert_includes user.errors[:time_zone], "is not a recognized time zone"
  end

  test "rejects an unrecognized time zone" do
    user = build_user(time_zone: "Mars/Olympus")
    assert_not user.valid?
    assert_includes user.errors[:time_zone], "is not a recognized time zone"
  end

  test "accepts an international time zone" do
    assert build_user(time_zone: "London").valid?
  end

  test "an existing user can be updated without supplying a password" do
    assert users(:one).update(time_zone: "Eastern Time (US & Canada)")
  end

  def build_user(**overrides)
    User.new({ email_address: "new@example.com", password: "password123", time_zone: "Pacific Time (US & Canada)" }.merge(overrides))
  end
end
