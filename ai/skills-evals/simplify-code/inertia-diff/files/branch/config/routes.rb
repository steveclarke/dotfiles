Rails.application.routes.draw do
  resources :projects, only: %i[index show] do
    resources :tasks, only: :index
  end
  resources :tasks, only: %i[update destroy]
  get "search", to: "search#index"
end
