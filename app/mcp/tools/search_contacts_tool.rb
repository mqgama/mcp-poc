class SearchContactsTool < BaseContactTool
  tool_name "search_contacts"
  description "Search contacts by name, phone, city or neighborhood. Returns matching contacts with full details."

  input_schema(
    properties: {
      query: { type: "string", description: "Search term to match against name, phone, city or neighborhood" }
    },
    required: [ "query" ]
  )

  def self.call(query:, server_context: nil)
    contacts = contacts_scope.where(
      "name ILIKE :q OR phone ILIKE :q OR city ILIKE :q OR neighborhood ILIKE :q",
      q: "%#{query}%"
    ).order(:name).map { |c| serialize_contact(c) }

    MCP::Tool::Response.new([ { type: "text", text: contacts.to_json } ])
  end
end
