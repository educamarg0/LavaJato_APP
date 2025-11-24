Rails.application.routes.draw do
  resources :customers
  resources :services

  resources :orders do
    collection do
      get :dashboard
    end

    member do
      patch :update_status
    end
  end

  namespace :api do
    resources :orders, only: [:index, :create] do
      collection do
        get :dashboard
      end
    end
  end

  get "up" => "rails/health#show", as: :rails_health_check

  root "orders#index"
end
