Rails.application.routes.draw do
  get "cine_challenges/index"
  get "messages/create"
  devise_for :users
  get "home/index"
  get "/favicon.ico", to: redirect("/images/favicon.ico")

  # Reveal health status on /up
  get "up" => "rails/health#show", as: :rails_health_check

  # PWA routes
  get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest

  # Root and additional routes
  root "home#index"
  get "search", to: "contents#search", as: "search_contents"
  get "random_movies", to: "home#random_movies"

  resources :cinetune, only: [ :index ] do
    collection do
      post "choose"
      get "recommend"
    end
  end

  mount ActionCable.server => '/cable'

  resources :contents do
    resources :reviews, only: [ :create, :new, :show, :destroy ]
    resources :watchlist_items, only: [ :create ]
  end


  resources :watchlist_items
  resources :reviews
  resources :followings, only: [ :create, :destroy ]
  resources :badges, only: [ :index, :show ]
  resources :user_badges, only: [ :index ]
  resources :leaderboards, only: [ :index ]
  resources :watch_parties
  resources :user_watch_parties, only: [ :create ]
  resources :discussions do
    resources :comments, only: [ :create, :destroy ]
  end
  get "genres/:id/movies", to: "genres#movies", as: "movies_by_genre"
  get "directors/:id/movies", to: "directors#movies", as: "movies_by_director"
  get "actors/:id/movies", to: "actors#movies", as: "movies_by_actor"

  resources :challenges, only: [ :index, :show ]
  resources :user_challenges, only: [ :index ]

  resources :watch_parties do
    member do
      post "join"
    end
    resources :messages, only: [ :create ]
  end

  resources :cine_challenges, only: [:index, :show]

  end
