Rails.application.config.after_initialize do
  server = MCP::Server.new(
    name:    "agenda-mcp",
    version: "1.0.0",
    tools:   ContactToolsRegistry::ALL
  )
  Rails.application.config.mcp_transport =
    MCP::Server::Transports::StreamableHTTPTransport.new(server, enable_json_response: true, session_idle_timeout: 3600)
end
