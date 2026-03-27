class Games::GuessesController < ApplicationController
  def create
    @game = Game.find(params[:game_id])
    @guess = @game.guesses.find_by!(position: @game.current_position)
    @headline = @guess.headline

    user_said_onion = ActiveModel::Type::Boolean.new.cast(params[:guess][:is_onion])
    correct = user_said_onion == @headline.onion?

    @guess.update!(is_onion: user_said_onion, correct: correct, answered: true)

    @headline.increment!(:times_shown)
    @headline.increment!(:times_fooled) unless correct

    if @game.all_guessed?
      @game.record_score!
    end

    @correct = correct
    @last_round = @game.all_guessed?

    render partial: "games/reveal", locals: {
      game: @game,
      guess: @guess,
      headline: @headline,
      correct: @correct,
      last_round: @last_round
    }
  end
end
