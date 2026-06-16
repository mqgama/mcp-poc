class CreateContactTool < MCP::Tool
  tool_name "create_contact"
  description "Create a new contact in the address book."

  input_schema(
    properties: {
      name:     { type: "string", description: "Full name of the contact" },
      phone:    { type: "string", description: "Phone number (any format)" },
      birthday: { type: "string", description: "Birthday in YYYY-MM-DD format (optional)" }
    },
    required: ["name", "phone"]
  )

  def self.call(name:, phone:, birthday: nil, server_context: nil)
    contact = Contact.new(name: name, phone: phone, birthday: birthday)
    if contact.save
      data = { id: contact.id, name: contact.name, phone: contact.phone, birthday: contact.birthday&.strftime("%Y-%m-%d") }
      MCP::Tool::Response.new([{ type: "text", text: "Contact created: #{data.to_json}" }])
    else
      MCP::Tool::Response.new([{ type: "text", text: { error: contact.errors.full_messages.join(", ") }.to_json }], error: true)
    end
  end
end
