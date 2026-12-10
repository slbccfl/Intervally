require "test_helper"

class BoardOwnershipTest < ActiveSupport::TestCase
  test "a board requires an owner" do
    board = Board.new(name: "Orphan")
    assert_not board.valid?
    assert_includes board.errors[:user], "must exist"
  end

  test "reordering one user's boards does not change another user's positions" do
    first = Board.create!(name: "First", user: users(:two))
    second = Board.create!(name: "Second", user: users(:two))
    user_one_positions = users(:one).boards.order(:id).pluck(:id, :position)

    first.move_to_bottom

    assert_equal [ second.id, first.id ], users(:two).boards.where(id: [ first.id, second.id ]).order(:position).pluck(:id)
    assert_equal user_one_positions, users(:one).boards.order(:id).pluck(:id, :position)
  end

  test "a user reaches views and tasks through their boards" do
    assert_includes users(:one).views, views(:unassigned)
    assert_includes users(:one).views, views(:secondary)
    assert_includes users(:one).tasks, tasks(:one)
  end

  test "a user reaches only their own views and tasks" do
    assert_equal [ views(:two_unassigned) ], users(:two).views.to_a
    assert_not_includes users(:one).views, views(:two_unassigned)
    assert_empty users(:two).tasks
  end
end
