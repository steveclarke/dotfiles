Rails.application.routes.draw do
  resources :clients, only: %i[index show]
  resources :invoices, only: %i[index show create] do
    resources :reminders, only: %i[index create]
  end
end
