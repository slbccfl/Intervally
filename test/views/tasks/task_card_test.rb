require "test_helper"

class TaskCardTest < ActionView::TestCase
  test "a task with cycle 0 is shown as one-time with no due ratio" do
    task = Task.create!(title: "zero", due_on: Date.current + 3, cycle: 0, priority: 1, view: views(:unassigned))

    render partial: "tasks/task", locals: { task: task }

    assert_includes rendered, "One-time task"
    assert_not_includes rendered, "Due Ratio:"
  end
end
