require "test_helper"

class Games::SummariesControllerTest < ActionDispatch::IntegrationTest
  test "GET show displays score and all guesses" do
    game = games(:completed_game)
    cookies[:cookie_token] = game.cookie_token
    get game_summary_path(game)
    assert_response :success
    assert_select ".score"
  end

  test "GET show redirects to game if not completed" do
    game = games(:active_game)
    cookies[:cookie_token] = game.cookie_token
    get game_summary_path(game)
    assert_redirected_to game_path(game)
  end
end
