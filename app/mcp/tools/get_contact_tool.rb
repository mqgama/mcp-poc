class GetContactTool < MCP::Tool
  tool_name "get_contact"
  description "Get a single contact by ID. Returns full contact details."

  input_schema(
    properties: {
      id: { type: "integer", description: "The contact ID" }
    },
    required: ["id"]
  )

  def self.call(id:, server_context: nil)
    contact = Contact.find_by(id: id)
    if contact
      data = { id: contact.id, name: contact.name, phone: contact.phone, birthday: contact.birthday&.strftime("%Y-%m-%d") }
      MCP::Tool::Response.new([{ type: "text", text: data.to_json }])
    else
      MCP::Tool::Response.new([{ type: "text", text: { error: "Contact not found" }.to_json }], error: true)
    end
  end
end
