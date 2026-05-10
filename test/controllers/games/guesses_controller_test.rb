require "test_helper"

class Games::GuessesControllerTest < ActionDispatch::IntegrationTest
  setup do
    post games_path
    @game = Game.last
  end

  test "POST create updates the current guess with user's answer" do
    first_guess = @game.guesses.find_by(position: 1)
    headline = first_guess.headline
    correct_answer = headline.onion?

    post game_guesses_path(@game), params: { guess: { is_onion: correct_answer } }
    assert_response :success

    first_guess.reload
    assert_equal correct_answer, first_guess.is_onion
    assert first_guess.correct
  end

  test "POST create increments headline times_shown" do
    first_guess = @game.guesses.find_by(position: 1)
    headline = first_guess.headline
    original_shown = headline.times_shown

    post game_guesses_path(@game), params: { guess: { is_onion: headline.onion? } }

    headline.reload
    assert_equal original_shown + 1, headline.times_shown
  end

  test "POST create increments times_fooled on incorrect guess" do
    first_guess = @game.guesses.find_by(position: 1)
    headline = first_guess.headline
    original_fooled = headline.times_fooled
    wrong_answer = !headline.onion?

    post game_guesses_path(@game), params: { guess: { is_onion: wrong_answer } }

    headline.reload
    assert_equal original_fooled + 1, headline.times_fooled
  end

  test "POST create does not increment times_fooled on correct guess" do
    first_guess = @game.guesses.find_by(position: 1)
    headline = first_guess.headline
    original_fooled = headline.times_fooled

    post game_guesses_path(@game), params: { guess: { is_onion: headline.onion? } }

    headline.reload
    assert_equal original_fooled, headline.times_fooled
  end

  test "POST create renders reveal partial via Turbo Frame" do
    post game_guesses_path(@game),
      params: { guess: { is_onion: true } },
      headers: { "Turbo-Frame" => "game_round" }
    assert_response :success
    assert_select "turbo-frame#game_round"
  end
end
