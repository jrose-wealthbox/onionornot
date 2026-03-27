Rails.application.routes.draw do
  root "games#new"

  resources :games, only: [:new, :create, :show] do
    resource :summary, only: [:show], controller: "games/summaries"
    resources :guesses, only: [:create], controller: "games/guesses"
  end

  get "up" => "rails/health#show", as: :rails_health_check
end
