class Games::SummariesController < ApplicationController
  def show
    @game = Game.find(params[:game_id])

    unless @game.completed?
      redirect_to game_path(@game)
      return
    end

    @guesses = @game.guesses.includes(:headline).order(:position)
  end
end
