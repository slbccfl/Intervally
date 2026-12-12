require "test_helper"

class TaskScopingTest < ActionDispatch::IntegrationTest
  TURBO = { "Accept" => "text/vnd.turbo-stream.html" }.freeze

  setup do
    @other = Task.create!(title: "Two private task", due_on: Date.current, view: views(:two_unassigned))
    sign_in_as users(:one)
  end

  test "another user's task cannot be edited" do
    get edit_task_url(@other)
    assert_response :not_found
  end

  test "another user's task cannot be updated" do
    patch task_url(@other), params: { task: { title: "Hijacked" } }
    assert_response :not_found
    assert_equal "Two private task", @other.reload.title
  end

  test "another user's task cannot be updated with a Turbo Stream request" do
    patch task_url(@other), params: { task: { title: "Hijacked" } }, headers: TURBO
    assert_response :not_found
    assert_equal "Two private task", @other.reload.title
  end

  test "another user's task cannot be destroyed" do
    assert_no_difference "Task.count" do
      delete task_url(@other), headers: TURBO
    end
    assert_response :not_found
  end

  test "another user's task cannot be completed" do
    patch toggle_status_task_url(@other), params: { completed: "true" }, headers: TURBO
    assert_response :not_found
    assert_not @other.reload.completed
  end

  test "another user's task cannot be reassigned" do
    patch reassign_view_task_url(@other), params: { view_id: views(:unassigned).id }, headers: TURBO
    assert_response :not_found
    assert_equal views(:two_unassigned).id, @other.reload.view_id
  end

  test "a task cannot be reassigned to another user's view" do
    patch reassign_view_task_url(tasks(:one)), params: { view_id: views(:two_unassigned).id }, headers: TURBO
    assert_response :not_found
    assert_equal views(:unassigned).id, tasks(:one).reload.view_id
  end

  test "a task cannot be moved to another user's view through the edit form" do
    patch task_url(tasks(:one)), params: { task: { view_id: views(:two_unassigned).id } }, headers: TURBO
    assert_response :not_found
    assert_equal views(:unassigned).id, tasks(:one).reload.view_id
  end

  test "a task cannot be created in another user's view" do
    assert_no_difference "Task.count" do
      post tasks_url, params: { task: { title: "Sneaky", due_on: Date.current, view_id: views(:two_unassigned).id } }
    end
    assert_response :not_found
  end

  test "the new task form cannot be opened for another user's view" do
    get new_task_url, params: { view_id: views(:two_unassigned).id }
    assert_response :not_found
  end
end
