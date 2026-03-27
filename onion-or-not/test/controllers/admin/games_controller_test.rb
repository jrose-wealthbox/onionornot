require "test_helper"

class Admin::GamesControllerTest < ActionDispatch::IntegrationTest
  test "GET index lists games" do
    get admin_games_path
    assert_response :success
    assert_select "table"
  end

  test "GET show displays game details" do
    game = games(:completed_game)
    get admin_game_path(game)
    assert_response :success
    assert_select "h1", /Game ##{game.id}/
  end
end
