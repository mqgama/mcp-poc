Rails.application.config.after_initialize do
  tools = [
    ListContactsTool,
    GetContactTool,
    CreateContactTool,
    UpdateContactTool,
    DeleteContactTool,
    SearchContactsTool
  ]
  server = MCP::Server.new(name: "agenda-mcp", version: "1.0.0", tools: tools)
  Rails.application.config.mcp_transport =
    MCP::Server::Transports::StreamableHTTPTransport.new(server, stateless: true, enable_json_response: true)
end
