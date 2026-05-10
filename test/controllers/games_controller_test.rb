require "test_helper"

class GamesControllerTest < ActionDispatch::IntegrationTest
  test "GET new renders landing page" do
    get root_path
    assert_response :success
    assert_select "h1", /Onion Or Not/
  end

  test "POST create starts a new game and redirects to show" do
    post games_path
    assert_response :redirect

    game = Game.last
    assert_not_nil game
    assert_equal 7, game.guesses.count
    follow_redirect!
    assert_response :success
  end

  test "POST create assigns headlines to game positions 1-7" do
    post games_path
    game = Game.last
    positions = game.guesses.pluck(:position).sort
    assert_equal [1, 2, 3, 4, 5, 6, 7], positions
  end

  test "GET show displays current headline" do
    post games_path
    game = Game.last
    get game_path(game)
    assert_response :success
    assert_select "turbo-frame#game_round"
  end

  test "GET show redirects to summary when game is completed" do
    game = games(:completed_game)
    game.update!(completed_at: Time.current)
    cookies[:cookie_token] = game.cookie_token
    get game_path(game)
    assert_redirected_to game_summary_path(game)
  end
end
