require "test_helper"

class BoardPageIsolationTest < ActionDispatch::IntegrationTest
  setup do
    View.create!(name: "Two Column", board: boards(:two_default))
    Task.create!(title: "Two Task Title", due_on: Date.current, view: views(:two_unassigned))
  end

  test "a user's Board page shows only their own Views and Tasks" do
    sign_in_as users(:one)
    get board_url(boards(:default))
    assert_response :success
    assert_includes response.body, "Secondary View"
    assert_includes response.body, "Task One"
    assert_not_includes response.body, "Two Column"
    assert_not_includes response.body, "Two Task Title"
  end

  test "the other user's Board page shows only their own Views and Tasks" do
    sign_in_as users(:two)
    get board_url(boards(:two_default))
    assert_response :success
    assert_includes response.body, "Two Column"
    assert_includes response.body, "Two Task Title"
    assert_not_includes response.body, "Secondary View"
    assert_not_includes response.body, "Task One"
  end
end
