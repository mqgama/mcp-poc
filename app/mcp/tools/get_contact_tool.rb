class GetContactTool < BaseContactTool
  tool_name "get_contact"
  description "Get a single contact by ID, including full address details."

  input_schema(
    properties: {
      id: { type: "integer", description: "The contact ID" }
    },
    required: [ "id" ]
  )

  def self.call(id:, server_context: nil)
    contact = contacts_scope.find_by(id: id)
    if contact
      MCP::Tool::Response.new([ { type: "text", text: serialize_contact(contact).to_json } ])
    else
      MCP::Tool::Response.new([ { type: "text", text: { error: "Contact not found" }.to_json } ], error: true)
    end
  end
end
