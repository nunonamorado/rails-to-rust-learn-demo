Rails.application.routes.draw do
  root "tickets#index"

  resource :session, only: %i[ new create destroy ]
  resources :tickets do
    resources :comments, only: :create
  end

  # Returns 200 if the app boots with no exceptions, otherwise 500. Used by uptime monitors.
  get "up" => "rails/health#show", as: :rails_health_check
end
