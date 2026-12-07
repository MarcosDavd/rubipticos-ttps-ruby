Rails.application.routes.draw do
  root "paginas#inicio"
  get "como-se-juega", to: "paginas#como_se_juega", as: :como_se_juega
  get "home", to: "home#index", as: :home
  get "tabla-de-posiciones", to: "leaderboard#index", as: :leaderboard
  resource :session
  resource :player, only: %i[new create edit update destroy show]
  resources :passwords, param: :token


  resources :games do
    collection do
      get :play_now
    end
  end

  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html
  namespace :admin do
    resources :users, only: %i[index new create edit update] do
      member do
        patch :activate
        patch :deactivate
      end
    end
    resources :cryptics, only: [ :index ] do
      member do
        patch :activate
        patch :deactivate
        get :statistics
      end
    end
    resource :points, only: %i[edit update]
    resource :settings, only: %i[edit update]
    resources :players, only: %i[index] do
      member do
        patch :block
        patch :unblock
      end

      collection do
        patch :reset
      end
    end
  end

  scope path: "admin", as: "admin" do
    patch "synchronizations/settings",
          to: "cryptic_sync#update_settings",
          as: :synchronization_settings
    resources :synchronizations,
              controller: "cryptic_sync",
              only: %i[index show create]
    resources :stats, only: %i[index]
  end

  resources :stats, only: %i[index]

  resources :games, only: %i[new create show] do
    member do
      patch :start
      post :hint
      post :answer
      patch :surrender
    end
  end


  # resources :synchronizations, controller: "cryptic_sync", only: %i[index show create]
  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
  match "/admin", to: "errors#admin_not_found", via: :all
  match "/admin/*path", to: "errors#admin_not_found", via: :all
  match "*path", to: "errors#not_found", via: :all
end
