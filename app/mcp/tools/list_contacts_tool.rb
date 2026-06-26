class ListContactsTool < BaseContactTool
  tool_name "list_contacts"
  description "List all contacts in the address book, including address details when available."

  def self.call(server_context: nil)
    contacts = contacts_scope.order(:name).map { |c| serialize_contact(c) }
    MCP::Tool::Response.new([ { type: "text", text: contacts.to_json } ])
  end
end
