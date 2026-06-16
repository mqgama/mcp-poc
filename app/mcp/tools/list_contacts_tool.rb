class ListContactsTool < MCP::Tool
  tool_name "list_contacts"
  description "List all contacts in the address book. Returns id, name, phone and birthday for each contact."

  def self.call(server_context: nil)
    contacts = Contact.order(:name).map do |c|
      { id: c.id, name: c.name, phone: c.phone, birthday: c.birthday&.strftime("%Y-%m-%d") }
    end
    MCP::Tool::Response.new([{ type: "text", text: contacts.to_json }])
  end
end
