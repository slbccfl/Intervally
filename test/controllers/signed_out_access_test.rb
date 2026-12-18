require "test_helper"

class SignedOutAccessTest < ActionDispatch::IntegrationTest
  test "a signed-out visitor is sent to sign in from every protected endpoint" do
    board = boards(:secondary)
    view = views(:secondary)
    task = tasks(:one)
    requests = [
      [ :get, root_path ],
      [ :get, board_path(boards(:default)) ],
      [ :get, new_board_path ],
      [ :post, boards_path, { board: { name: "Sneaky" } } ],
      [ :get, edit_board_path(board) ],
      [ :patch, board_path(board), { board: { name: "Sneaky" } } ],
      [ :delete, board_path(board) ],
      [ :patch, move_board_path(board), { position: 1 } ],
      [ :get, new_view_path ],
      [ :post, views_path, { view: { name: "Sneaky" } } ],
      [ :get, edit_view_path(view) ],
      [ :patch, view_path(view), { view: { name: "Sneaky" } } ],
      [ :delete, view_path(view) ],
      [ :patch, move_view_path(view), { position: 1 } ],
      [ :patch, reassign_board_view_path(view), { board_id: boards(:default).id } ],
      [ :get, new_task_path ],
      [ :post, tasks_path, { task: { title: "Sneaky", due_on: Date.current } } ],
      [ :get, edit_task_path(task) ],
      [ :patch, task_path(task), { task: { title: "Sneaky" } } ],
      [ :delete, task_path(task) ],
      [ :patch, toggle_status_task_path(task), { completed: "true" } ],
      [ :patch, reassign_view_task_path(task), { view_id: view.id } ],
      [ :get, edit_time_zone_path ],
      [ :patch, time_zone_path, { user: { time_zone: "London" } } ],
      [ :delete, session_path ]
    ]

    assert_no_difference [ "Board.count", "View.count", "Task.count" ] do
      requests.each do |verb, path, params|
        public_send(verb, path, params: params)
        assert_redirected_to new_session_url, "#{verb.upcase} #{path} should send a signed-out visitor to sign in"
      end
    end
  end

  test "the sign-in and sign-up pages and the health check stay open" do
    get new_session_url
    assert_response :success
    get new_sign_up_url
    assert_response :success
    get rails_health_check_url
    assert_response :success
  end
end
