class McpAuthMiddleware
  def initialize(app)
    @app = app
  end

  def call(env)
    return @app.call(env) unless env["PATH_INFO"] == "/mcp"

    token = env["HTTP_AUTHORIZATION"].to_s.delete_prefix("Bearer ").strip
    user  = token.present? ? User.find_by(api_key: token) : nil

    unless user
      return [ 401,
               { "Content-Type" => "application/json" },
               [ '{"error":"unauthorized"}' ] ]
    end

    Current.user = user
    @app.call(env)
  end
end
