Rails.application.routes.draw do

  resources :users, only: :show
  resource :profile, only: [:edit, :update] 
  resource :session
  resource :registration, only: [:new, :create]
  resources :passwords, param: :token


  resources :animes do
    resources :votes, only: [:create, :destroy]
    resources :comments, only: [:create, :destroy]
    resource  :watch_status, only: [:create, :update, :destroy]   # ← add this line
  end

  get "/random", to: "animes#random", as: :random_anime
get "up" => "rails/health#show", as: :rails_health_check
  get "/about",   to: "pages#about",   as: :about
  get "/privacy", to: "pages#privacy", as: :privacy



  root "animes#index"
end
