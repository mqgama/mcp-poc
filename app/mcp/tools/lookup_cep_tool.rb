class LookupCepTool < BaseContactTool
  tool_name "lookup_cep"
  description "Look up a Brazilian address by CEP (zip code). Returns street, neighborhood, city and state. Always call this tool when the user provides a CEP, before creating or updating a contact."

  input_schema(
    properties: {
      cep: { type: "string", description: "Brazilian CEP, e.g. '01001-000' or '01001000'" }
    },
    required: [ "cep" ]
  )

  def self.call(cep:, server_context: nil)
    result = ViaCepClient.new.lookup(cep)
    MCP::Tool::Response.new([ { type: "text", text: result.to_json } ])
  end
end
