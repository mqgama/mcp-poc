class EnrichContactAddressTool < BaseContactTool
  tool_name "enrich_contact_address"
  description "Fetch the full address from ViaCEP using the contact's registered CEP and save it. Use this when the user asks to update or complete the address of a contact without providing a new CEP — it reads the existing zipcode from the contact and fills in street, neighborhood, city, and state automatically."

  input_schema(
    properties: {
      id: { type: "integer", description: "The contact ID whose registered CEP will be used for the address lookup" }
    },
    required: [ "id" ]
  )

  def self.call(id:, server_context: nil)
    contact = contacts_scope.find_by(id: id)
    return error_response("Contact not found") unless contact
    return error_response("Contact has no registered CEP") if contact.zipcode.blank?

    result = ViaCepClient.new.lookup(contact.zipcode)
    return error_response(result[:error]) if result[:error]

    if contact.update(result)
      MCP::Tool::Response.new([ { type: "text", text: "Address updated from CEP #{contact.zipcode}: #{serialize_contact(contact).to_json}" } ])
    else
      error_response(contact.errors.full_messages.join(", "))
    end
  end

  def self.error_response(message)
    MCP::Tool::Response.new([ { type: "text", text: { error: message }.to_json } ], error: true)
  end
end
