require "test_helper"

class DefaultLookupsTest < ActionDispatch::IntegrationTest
  setup do
    @default = boards(:two_default)
    @unassigned = views(:two_unassigned)
    sign_in_as users(:two)
  end

  test "the root redirects to the signed-in user's own Default board" do
    get root_url
    assert_redirected_to board_url(@default)
  end

  test "a view created without a board lands on the signed-in user's Default board" do
    post views_url, params: { view: { name: "Mine" } }
    assert_equal @default.id, View.find_by!(name: "Mine").board_id
  end

  test "a task created without a view lands in the signed-in user's Unassigned view" do
    post tasks_url, params: { task: { title: "Mine", due_on: Date.current } }
    assert_equal @unassigned.id, Task.find_by!(title: "Mine").view_id
  end
end
