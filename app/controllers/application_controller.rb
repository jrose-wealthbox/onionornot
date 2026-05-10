class ApplicationController < ActionController::Base
  before_action :ensure_cookie_token

  private

  def cookie_token
    cookies[:cookie_token]
  end

  def ensure_cookie_token
    return if cookies[:cookie_token].present?
    cookies.permanent[:cookie_token] = SecureRandom.uuid
  end
end
