require "test_helper"

class DueLabelTimeZoneTest < ActionDispatch::IntegrationTest
  # 06:00 UTC on 11 Dec is 22:00 on 10 Dec in Pacific time and 01:00 on 11 Dec in Eastern time.
  BOUNDARY = Time.utc(2026, 12, 11, 6, 0, 0)

  test "the same due date reads as a different number of days away in different time zones" do
    users(:two).update!(time_zone: "Eastern Time (US & Canada)")
    due = Date.new(2026, 12, 11)
    Task.create!(title: "Pacific due", due_on: due, view: views(:unassigned))
    Task.create!(title: "Eastern due", due_on: due, view: views(:two_unassigned))

    travel_to BOUNDARY do
      sign_in_as users(:one)
      get board_url(boards(:default))
      assert_includes response.body, "(Due in 1 days)"
      assert_not_includes response.body, "(Due in 0 days)"

      sign_in_as users(:two)
      get board_url(boards(:two_default))
      assert_includes response.body, "(Due in 0 days)"
      assert_not_includes response.body, "(Due in 1 days)"
    end
  end
end
