class UpdateContactTool < BaseContactTool
  tool_name "update_contact"
  description "Update an existing contact. WARNING: if the user mentioned a CEP, you MUST call lookup_cep BEFORE this tool and pass all fields it returns (street, neighborhood, city, state, zipcode) here. Never pass zipcode alone without those fields."

  input_schema(
    properties: {
      id:       { type: "integer", description: "The contact ID to update" },
      name:     { type: "string",  description: "New name (optional)" },
      phone:    { type: "string",  description: "New phone number (optional)" },
      birthday: { type: "string",  description: "New birthday in YYYY-MM-DD format (optional)" }
    }.merge(ADDRESS_PROPERTIES),
    required: [ "id" ]
  )

  def self.call(id:, name: nil, phone: nil, birthday: nil, server_context: nil, **address)
    contact = contacts_scope.find_by(id: id)
    return MCP::Tool::Response.new([ { type: "text", text: { error: "Contact not found" }.to_json } ], error: true) unless contact

    address = resolve_address(address)
    attrs = { name: name, phone: phone, birthday: birthday }.merge(address).compact
    if contact.update(attrs)
      MCP::Tool::Response.new([ { type: "text", text: "Contact updated: #{serialize_contact(contact).to_json}" } ])
    else
      MCP::Tool::Response.new([ { type: "text", text: { error: contact.errors.full_messages.join(", ") }.to_json } ], error: true)
    end
  end
end
