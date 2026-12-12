require "test_helper"

class TaskFormDropdownTest < ActionDispatch::IntegrationTest
  setup do
    other_board = Board.create!(name: "Two private board", user: users(:two))
    View.create!(name: "Two private view", board: other_board)
    sign_in_as users(:one)
  end

  test "the new task form lists only the signed-in user's boards and views" do
    get new_task_url
    assert_response :success
    assert_includes response.body, "Secondary View"
    assert_not_includes response.body, "Two private board"
    assert_not_includes response.body, "Two private view"
  end

  test "the edit task form lists only the signed-in user's boards and views" do
    get edit_task_url(tasks(:one))
    assert_response :success
    assert_includes response.body, "Secondary View"
    assert_not_includes response.body, "Two private board"
    assert_not_includes response.body, "Two private view"
  end
end
