Rails.application.routes.draw do
  devise_for :users, controllers: { omniauth_callbacks: 'users/omniauth_callbacks' }

  resources :asset_uploads, only: %i[index new create]

  get "up" => "rails/health#show", as: :rails_health_check

  # --- ONBOARDING ROUTES ---
  get 'onboarding', to: 'onboarding#index', as: :onboarding
  post 'onboarding/link_account', to: 'onboarding#link_account', as: :onboarding_link_account
  post 'onboarding/create_under_user', to: 'onboarding#create_under_user', as: :onboarding_create_under_user
  post 'onboarding/create_under_mcc', to: 'onboarding#create_under_mcc', as: :onboarding_create_under_mcc

  # --- DASHBOARD ---
  get 'dashboard', to: 'dashboard#index', as: :dashboard
  root "dashboard#index"
end