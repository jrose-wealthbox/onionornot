require "test_helper"

class GuessTest < ActiveSupport::TestCase
  test "belongs to game and headline" do
    guess = guesses(:completed_guess_one)
    assert_equal games(:completed_game), guess.game
    assert_equal headlines(:onion_headline), guess.headline
  end

  test "validates presence of position and is_onion" do
    guess = Guess.new(game: games(:active_game), headline: headlines(:real_headline))
    assert_not guess.valid?
    assert_includes guess.errors[:position], "can't be blank"
  end
end
