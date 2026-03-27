class Admin::BaseController < ApplicationController
  layout "admin"

  private

  def page
    [params[:page].to_i, 1].max
  end

  def per_page
    25
  end
end
