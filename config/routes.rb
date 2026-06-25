Rails.application.routes.draw do
  mount ->(env) { Rails.application.config.mcp_transport.call(env) }, at: "/mcp"

  get "up" => "rails/health#show", as: :rails_health_check
end
