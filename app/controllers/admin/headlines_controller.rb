class Admin::HeadlinesController < Admin::BaseController
  def index
    @headlines = Headline.order(created_at: :desc)
    @headlines = @headlines.where(active: params[:active] == "true") if params[:active].present?
    @headlines = @headlines.where(source: params[:source]) if params[:source].present?
    @total = @headlines.count
    @headlines = @headlines.offset((page - 1) * per_page).limit(per_page)
    @sources = Headline.distinct.pluck(:source).sort
  end

  def toggle_active
    headline = Headline.find(params[:id])
    headline.update!(active: !headline.active)
    render json: { active: headline.active }
  end
end
