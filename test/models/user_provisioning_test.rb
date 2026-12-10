require "test_helper"

class UserProvisioningTest < ActiveSupport::TestCase
  test "creating a user creates exactly one marked Default board and one marked Unassigned view" do
    user = build_user
    user.save!

    assert_equal 1, user.boards.count
    board = user.boards.first
    assert_equal Board::DEFAULT_NAME, board.name
    assert board.is_default?

    assert_equal 1, user.views.count
    view = user.views.first
    assert_equal View::UNASSIGNED_NAME, view.name
    assert view.is_unassigned?
    assert_equal board.id, view.board_id
  end

  test "a failure while provisioning leaves no user behind" do
    user = build_user
    user.define_singleton_method(:create_default_board_and_unassigned_view) { raise ActiveRecord::RecordInvalid }

    assert_no_difference [ "User.count", "Board.count", "View.count" ] do
      assert_raises(ActiveRecord::RecordInvalid) { user.save! }
    end
  end

  test "each new user gets their own pair" do
    first = build_user(email_address: "first@example.com")
    second = build_user(email_address: "second@example.com")
    first.save!
    second.save!

    assert_equal 1, first.boards.where(is_default: true).count
    assert_equal 1, second.boards.where(is_default: true).count
    assert_not_equal first.boards.first.id, second.boards.first.id
  end

  private
    def build_user(**overrides)
      User.new({ email_address: "new@example.com", password: "password123", time_zone: "Pacific Time (US & Canada)" }.merge(overrides))
    end
end
