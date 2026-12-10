require "test_helper"

class SeedsTest < ActiveSupport::TestCase
  test "seeds create nothing when users exist but have no boards" do
    Task.delete_all
    View.delete_all
    Board.delete_all

    Rails.application.load_seed

    assert_operator User.count, :>, 0
    assert_equal 0, Board.count
    assert_equal 0, View.count
  end

  test "seeds create nothing when no user exists" do
    Task.delete_all
    View.delete_all
    Board.delete_all
    Session.delete_all
    User.delete_all

    Rails.application.load_seed

    assert_equal 0, Board.count
    assert_equal 0, View.count
  end
end
