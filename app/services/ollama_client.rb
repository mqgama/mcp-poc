require "net/http"

class OllamaClient
  URL          = URI("http://localhost:11434/api/chat").freeze
  DEFAULT_MODEL = "qwen2.5:3b"
  READ_TIMEOUT  = 120

  def initialize(model: DEFAULT_MODEL)
    @model = model
  end

  def chat(messages:, tools: [])
    http = Net::HTTP.new(URL.host, URL.port)
    http.read_timeout = READ_TIMEOUT

    request = Net::HTTP::Post.new(URL.path, "Content-Type" => "application/json")
    request.body = {
      model:    @model,
      messages: messages,
      tools:    tools,
      stream:   false,
      options:  { temperature: 0 }
    }.to_json

    JSON.parse(http.request(request).body)
  end
end
