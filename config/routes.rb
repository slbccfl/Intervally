Rails.application.routes.draw do
  resource :session
  resource :sign_up, only: %i[ new create ]
  resource :time_zone, only: %i[ edit update ]
  get "help" => "help#show", as: :help
  get "up" => "rails/health#show", as: :rails_health_check

  root to: "boards#root"

  resources :tasks, except: [ :index, :show ] do
    member do
      patch :toggle_status
      patch :reassign_view
    end
  end

  resources :views, except: [ :index, :show ] do
    member do
      patch :move
      patch :reassign_board
    end
  end

  resources :boards, only: %i[ show new create edit update destroy ] do
    member do
      patch :move
    end
  end


  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  # get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  # root "posts#index"
end
