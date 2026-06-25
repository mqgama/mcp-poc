Rails.application.config.middleware.use OmniAuth::Builder do
  provider :github,
    Rails.application.credentials.dig(:github_oauth, :client_id)     || ENV["GITHUB_CLIENT_ID"],
    Rails.application.credentials.dig(:github_oauth, :client_secret) || ENV["GITHUB_CLIENT_SECRET"],
    scope: "read:user,user:email"
end

OmniAuth.config.allowed_request_methods = %i[post]
OmniAuth.config.silence_get_warning     = true
