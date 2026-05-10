class GamesController < ApplicationController
  def new
  end

  def create
    seen_headline_ids = Game.where(cookie_token: cookie_token)
      .joins(:guesses)
      .pluck("guesses.headline_id")
      .uniq

    headlines = Headline.weighted_selection(
      count: Game::ROUNDS,
      exclude_ids: seen_headline_ids
    )

    game = Game.create!(
      cookie_token: cookie_token,
      started_at: Time.current
    )

    headlines.each_with_index do |headline, index|
      game.guesses.create!(
        headline: headline,
        position: index + 1,
        is_onion: false,
        correct: false
      )
    end

    redirect_to game_path(game)
  end

  def show
    @game = Game.find(params[:id])

    if @game.completed?
      redirect_to game_summary_path(@game)
      return
    end

    @current_guess = @game.guesses.find_by(position: @game.current_position)
    @current_headline = @current_guess&.headline
  end
end
