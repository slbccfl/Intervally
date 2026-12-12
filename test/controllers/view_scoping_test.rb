require "test_helper"

class ViewScopingTest < ActionDispatch::IntegrationTest
  TURBO = { "Accept" => "text/vnd.turbo-stream.html" }.freeze

  setup do
    @other = View.create!(name: "Two private view", board: boards(:two_default))
    sign_in_as users(:one)
  end

  test "another user's view cannot be edited" do
    get edit_view_url(@other)
    assert_response :not_found
  end

  test "another user's view cannot be updated" do
    patch view_url(@other), params: { view: { name: "Hijacked" } }
    assert_response :not_found
    assert_equal "Two private view", @other.reload.name
  end

  test "another user's view cannot be updated with a Turbo Stream request" do
    patch view_url(@other), params: { view: { name: "Hijacked" } }, headers: TURBO
    assert_response :not_found
    assert_equal "Two private view", @other.reload.name
  end

  test "another user's view cannot be destroyed" do
    assert_no_difference "View.count" do
      delete view_url(@other)
    end
    assert_response :not_found
  end

  test "another user's view cannot be moved" do
    original_position = @other.position
    patch move_view_url(@other), params: { position: 1 }
    assert_response :not_found
    assert_equal original_position, @other.reload.position
  end

  test "another user's view cannot be reassigned to a board" do
    patch reassign_board_view_url(@other), params: { board_id: boards(:default).id }, headers: TURBO
    assert_response :not_found
    assert_equal boards(:two_default).id, @other.reload.board_id
  end

  test "a view cannot be reassigned to another user's board" do
    patch reassign_board_view_url(views(:secondary)), params: { board_id: boards(:two_default).id }, headers: TURBO
    assert_response :not_found
    assert_equal boards(:default).id, views(:secondary).reload.board_id
  end

  test "a view cannot be created on another user's board" do
    assert_no_difference "View.count" do
      post views_url, params: { board_id: boards(:two_default).id, view: { name: "Sneaky" } }
    end
    assert_response :not_found
  end

  test "the new view form cannot be opened for another user's board" do
    get new_view_url, params: { board_id: boards(:two_default).id }
    assert_response :not_found
  end
end
