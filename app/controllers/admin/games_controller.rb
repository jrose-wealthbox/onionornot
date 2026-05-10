class Admin::GamesController < Admin::BaseController
  def index
    @games = Game.order(created_at: :desc)
      .offset((page - 1) * per_page)
      .limit(per_page)
    @total = Game.count
  end

  def show
    @game = Game.find(params[:id])
    @guesses = @game.guesses.includes(:headline).order(:position)
  end
end
