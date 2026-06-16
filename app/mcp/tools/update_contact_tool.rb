class UpdateContactTool < MCP::Tool
  tool_name "update_contact"
  description "Update an existing contact. Only the provided fields will be changed."

  input_schema(
    properties: {
      id:       { type: "integer", description: "The contact ID to update" },
      name:     { type: "string",  description: "New name (optional)" },
      phone:    { type: "string",  description: "New phone number (optional)" },
      birthday: { type: "string",  description: "New birthday in YYYY-MM-DD format (optional)" }
    },
    required: ["id"]
  )

  def self.call(id:, name: nil, phone: nil, birthday: nil, server_context: nil)
    contact = Contact.find_by(id: id)
    return MCP::Tool::Response.new([{ type: "text", text: { error: "Contact not found" }.to_json }], error: true) unless contact

    attrs = { name: name, phone: phone, birthday: birthday }.compact
    if contact.update(attrs)
      data = { id: contact.id, name: contact.name, phone: contact.phone, birthday: contact.birthday&.strftime("%Y-%m-%d") }
      MCP::Tool::Response.new([{ type: "text", text: "Contact updated: #{data.to_json}" }])
    else
      MCP::Tool::Response.new([{ type: "text", text: { error: contact.errors.full_messages.join(", ") }.to_json }], error: true)
    end
  end
end
