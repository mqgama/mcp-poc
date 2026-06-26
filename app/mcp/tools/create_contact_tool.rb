class CreateContactTool < BaseContactTool
  tool_name "create_contact"
  description "Create a new contact. WARNING: if the user mentioned a CEP, you MUST call lookup_cep BEFORE this tool and pass all fields it returns (street, neighborhood, city, state, zipcode) here. Never pass zipcode alone without those fields."

  input_schema(
    properties: {
      name:     { type: "string", description: "Full name" },
      phone:    { type: "string", description: "Phone number (any format)" },
      birthday: { type: "string", description: "Birthday in YYYY-MM-DD format (optional)" }
    }.merge(ADDRESS_PROPERTIES),
    required: [ "name", "phone" ]
  )

  def self.call(name:, phone:, birthday: nil, server_context: nil, **address)
    address = resolve_address(address)
    contact = contacts_scope.new(name: name, phone: phone, birthday: birthday, **address)
    if contact.save
      MCP::Tool::Response.new([ { type: "text", text: "Contact created: #{serialize_contact(contact).to_json}" } ])
    else
      MCP::Tool::Response.new([ { type: "text", text: { error: contact.errors.full_messages.join(", ") }.to_json } ], error: true)
    end
  end
end
