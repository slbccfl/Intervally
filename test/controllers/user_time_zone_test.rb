require "test_helper"

class UserTimeZoneTest < ActionDispatch::IntegrationTest
  # 06:00 UTC on 11 Dec is 22:00 on 10 Dec in Pacific time and 01:00 on 11 Dec in Eastern time.
  BOUNDARY = Time.utc(2026, 12, 11, 6, 0, 0)

  test "each request runs in the signed-in user's time zone" do
    users(:two).update!(time_zone: "Eastern Time (US & Canada)")
    pacific_task = Task.create!(title: "Pacific", due_on: Date.new(2026, 12, 1), cycle: 1, view: views(:unassigned))
    eastern_task = Task.create!(title: "Eastern", due_on: Date.new(2026, 12, 1), cycle: 1, view: views(:two_unassigned))

    travel_to BOUNDARY do
      sign_in_as users(:one)
      patch toggle_status_task_url(pacific_task)
      sign_in_as users(:two)
      patch toggle_status_task_url(eastern_task)
    end

    assert_equal Date.new(2026, 12, 11), pacific_task.reload.due_on
    assert_equal Date.new(2026, 12, 12), eastern_task.reload.due_on
  end
end
