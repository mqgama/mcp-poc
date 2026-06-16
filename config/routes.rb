Rails.application.routes.draw do
  mount ->(env) { Rails.application.config.mcp_transport.call(env) }, at: "/mcp"

  resources :contacts
  resources :chat, only: [:index, :create]

  get "up" => "rails/health#show", as: :rails_health_check

  root "contacts#index"
end
