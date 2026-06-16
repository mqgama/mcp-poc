class SearchContactsTool < MCP::Tool
  tool_name "search_contacts"
  description "Search contacts by name or phone number. Returns matching contacts."

  input_schema(
    properties: {
      query: { type: "string", description: "Search term to match against name or phone" }
    },
    required: ["query"]
  )

  def self.call(query:, server_context: nil)
    contacts = Contact.where("name ILIKE :q OR phone ILIKE :q", q: "%#{query}%")
                      .order(:name)
                      .map { |c| { id: c.id, name: c.name, phone: c.phone, birthday: c.birthday&.strftime("%Y-%m-%d") } }
    MCP::Tool::Response.new([{ type: "text", text: contacts.to_json }])
  end
end
