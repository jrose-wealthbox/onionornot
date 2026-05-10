require "test_helper"

class GameTest < ActiveSupport::TestCase
  test "current_position returns 1 when no guesses" do
    game = games(:active_game)
    assert_equal 1, game.current_position
  end

  test "current_position returns next position after guesses" do
    game = games(:completed_game)
    assert_equal 2, game.current_position
  end

  test "completed? returns false when completed_at is nil" do
    game = games(:active_game)
    assert_not game.completed?
  end

  test "completed? returns true when completed_at is set" do
    game = games(:completed_game)
    assert game.completed?
  end

  test "current_headline returns nil when game is complete" do
    game = games(:active_game)
    game.update!(completed_at: Time.current)
    assert_nil game.current_headline
  end
end
