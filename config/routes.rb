Rails.application.routes.draw do
  mount ->(env) { Rails.application.config.mcp_transport.call(env) }, at: "/mcp"

  # GitHub OAuth
  get  "/auth/github/callback", to: "sessions#create"
  get  "/auth/failure",         to: "sessions#failure"
  delete "/auth/signout",       to: "sessions#destroy", as: :signout

  # Profile — mostra e permite regenerar a api_key
  get  "/me",                   to: "profile#show",          as: :profile
  post "/me/regenerate_key",    to: "profile#regenerate_key", as: :regenerate_key_profile

  get "up" => "rails/health#show", as: :rails_health_check

  root "sessions#new"
end
