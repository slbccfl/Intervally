require "test_helper"

class BoardScopingTest < ActionDispatch::IntegrationTest
  setup do
    @other = Board.create!(name: "Two private board", user: users(:two))
    sign_in_as users(:one)
  end

  test "another user's board cannot be shown" do
    get board_url(@other)
    assert_response :not_found
  end

  test "another user's board cannot be edited" do
    get edit_board_url(@other)
    assert_response :not_found
  end

  test "another user's board cannot be updated" do
    patch board_url(@other), params: { board: { name: "Hijacked" } }
    assert_response :not_found
    assert_equal "Two private board", @other.reload.name
  end

  test "another user's board cannot be destroyed" do
    assert_no_difference "Board.count" do
      delete board_url(@other)
    end
    assert_response :not_found
  end

  test "another user's board cannot be destroyed with a Turbo Stream request" do
    assert_no_difference "Board.count" do
      delete board_url(@other), headers: { "Accept" => "text/vnd.turbo-stream.html" }
    end
    assert_response :not_found
  end

  test "another user's board cannot be moved" do
    original_position = @other.position
    patch move_board_url(@other), params: { position: 1 }
    assert_response :not_found
    assert_equal original_position, @other.reload.position
  end

  test "the sidebar lists only the signed-in user's boards" do
    get board_url(boards(:default))
    assert_response :success
    assert_includes response.body, boards(:secondary).name
    assert_not_includes response.body, "Two private board"
  end
end
