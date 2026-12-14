Rails.application.routes.draw do
  resources :projects, only: %i[index show]
  get "search", to: "search#index"
end
