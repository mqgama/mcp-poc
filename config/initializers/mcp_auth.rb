require Rails.root.join("app/middleware/mcp_auth_middleware")

Rails.application.config.middleware.use McpAuthMiddleware
