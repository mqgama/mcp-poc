class ChatAgent
  TOOLS_MAP = {
    "list_contacts"   => ListContactsTool,
    "get_contact"     => GetContactTool,
    "create_contact"  => CreateContactTool,
    "update_contact"  => UpdateContactTool,
    "delete_contact"  => DeleteContactTool,
    "search_contacts" => SearchContactsTool
  }.freeze

  SYSTEM_PROMPT = <<~PROMPT.freeze
    You are a contacts database assistant. Your answers must be derived MECHANICALLY from tool results only.

    BIRTHDAY FILTERING — follow this algorithm exactly:
    - Birthdays are stored as YYYY-MM-DD strings.
    - Month mapping: January=01, February=02, March=03, April=04, May=05, June=06,
      July=07, August=08, September=09, October=10, November=11, December=12.
    - A contact belongs to month X if and only if their birthday string contains "-XX-"
      where XX is the 2-digit month number. Example: "1985-03-22" is March.
    - Include ONLY contacts that pass this exact test. Exclude everyone else with zero commentary.

    GENERAL RULES:
    - Report ONLY information present in the tool results. Never add, infer, or assume.
    - Do not mention excluded contacts for any reason.
    - If no contacts match, say so concisely.
    - Respond in the same language the user used.
  PROMPT

  MAX_ITERATIONS = 10

  def initialize(client: OllamaClient.new)
    @client = client
  end

  def run(user_message)
    messages = [
      { role: "system", content: SYSTEM_PROMPT },
      { role: "user",   content: user_message }
    ]
    agent_loop(messages)
  end

  private

  def agent_loop(messages)
    MAX_ITERATIONS.times do
      response = @client.chat(messages: messages, tools: tool_definitions)
      msg      = response["message"]

      return msg["content"].to_s unless msg["tool_calls"].present?

      messages << msg
      msg["tool_calls"].each { |tc| messages << execute_tool_call(tc) }
    end

    "Could not complete the request after #{MAX_ITERATIONS} iterations."
  end

  def execute_tool_call(tool_call)
    name     = tool_call.dig("function", "name")
    raw_args = tool_call.dig("function", "arguments") || {}
    args     = raw_args.is_a?(String) ? JSON.parse(raw_args) : raw_args
    args     = args.transform_keys(&:to_sym)

    tool_class = TOOLS_MAP[name]
    result = if tool_class
      tool_class.call(**args, server_context: nil)
    else
      MCP::Tool::Response.new([{ type: "text", text: "Unknown tool: #{name}" }])
    end

    { role: "tool", content: result.content.map { |c| c[:text] || c["text"] }.join("\n") }
  end

  def tool_definitions
    TOOLS_MAP.values.map do |tool_class|
      schema = tool_class.input_schema_value.to_h
      {
        type: "function",
        function: {
          name:        tool_class.tool_name,
          description: tool_class.description_value,
          parameters:  {
            type:       schema[:type] || "object",
            properties: schema[:properties] || {},
            required:   schema[:required] || []
          }
        }
      }
    end
  end
end
