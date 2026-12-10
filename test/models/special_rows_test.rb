require "test_helper"

class SpecialRowsTest < ActiveSupport::TestCase
  test "a board named Default without the marker is an ordinary board" do
    board = Board.create!(name: Board::DEFAULT_NAME, user: users(:one))
    assert_not board.default?
    assert board.destroy
  end

  test "the marked Default board cannot be destroyed" do
    assert_not boards(:default).destroy
    assert_includes boards(:default).errors[:base], "The Default board cannot be deleted"
    assert Board.exists?(boards(:default).id)
  end

  test "destroying a board moves its views to the owner's Default board, not another user's" do
    other_default = Board.create!(name: "Default", user: users(:two), is_default: true)
    view = View.create!(name: "Moves", board: boards(:secondary))

    boards(:secondary).destroy

    assert_equal boards(:default).id, view.reload.board_id
    assert_equal 0, other_default.views.count
  end

  test "the database allows only one marked Default board per user" do
    assert_raises(ActiveRecord::RecordNotUnique) do
      Board.create!(name: "Second default", user: users(:one), is_default: true)
    end
  end

  test "a view named Unassigned without the marker is an ordinary view" do
    view = View.create!(name: View::UNASSIGNED_NAME, board: boards(:default))
    assert_not view.unassigned?
    assert view.destroy
  end

  test "the marked Unassigned view cannot be destroyed" do
    assert_not views(:unassigned).destroy
    assert_includes views(:unassigned).errors[:base], "The Unassigned view cannot be deleted"
    assert View.exists?(views(:unassigned).id)
  end

  test "destroying a view moves its tasks to the owner's Unassigned view, not another user's" do
    other_board = Board.create!(name: "Default", user: users(:two), is_default: true)
    other_unassigned = View.create!(name: "Unassigned", board: other_board, is_unassigned: true)
    task = Task.create!(title: "Moves", due_on: Date.current, view: views(:secondary))

    views(:secondary).destroy

    assert_equal views(:unassigned).id, task.reload.view_id
    assert_equal 0, other_unassigned.tasks.count
  end

  test "a user can have only one Unassigned view" do
    duplicate = View.new(name: "Another", board: boards(:secondary), is_unassigned: true)
    assert_not duplicate.valid?
    assert_includes duplicate.errors[:base], "Each user can have only one Unassigned view"
  end

  test "each user can have their own Unassigned view" do
    board = Board.create!(name: "Default", user: users(:two), is_default: true)
    assert View.new(name: "Unassigned", board: board, is_unassigned: true).valid?
  end

  test "an existing Unassigned view stays valid" do
    assert views(:unassigned).valid?
  end
end
