class DeleteContactTool < BaseContactTool
  tool_name "delete_contact"
  description "Delete a contact from the address book by ID."

  input_schema(
    properties: {
      id: { type: "integer", description: "The contact ID to delete" }
    },
    required: [ "id" ]
  )

  def self.call(id:, server_context: nil)
    contact = contacts_scope.find_by(id: id)
    if contact
      name = contact.name
      contact.destroy
      MCP::Tool::Response.new([ { type: "text", text: "Contact '#{name}' (ID #{id}) deleted successfully." } ])
    else
      MCP::Tool::Response.new([ { type: "text", text: { error: "Contact not found" }.to_json } ], error: true)
    end
  end
end
