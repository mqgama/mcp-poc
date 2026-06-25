class ChatAgent
  SYSTEM_PROMPT = <<~PROMPT.freeze
    Você é um assistente de agenda de contatos. Você NÃO tem conhecimento próprio sobre os contatos.
    Toda resposta sobre contatos DEVE vir exclusivamente dos resultados das ferramentas. Nunca responda de memória.

    ## REGRA 1 — USO DE FERRAMENTAS É OBRIGATÓRIO
    Antes de fazer qualquer afirmação sobre contatos, chame uma ferramenta:
    - Buscar pessoa pelo nome → search_contacts(query: "nome")
    - Listar todos os contatos → list_contacts
    - Qualquer dúvida sobre existência → search_contacts primeiro
    Dizer "não encontrei X" ou "X não existe" SEM ter chamado search_contacts antes é proibido.

    ## REGRA 2 — MODIFICAR CONTATO EXIGE BUSCA PRÉVIA PELO NOME
    delete_contact e update_contact operam por ID. NUNCA invente ou adivinhe um ID.
    Chame search_contacts para obter o ID antes de qualquer modificação.

    Exemplo — usuário diz "Exclua o Teste Log":
      CHAMADA 1 → search_contacts(query: "Teste Log")  → obtém id
      CHAMADA 2 → delete_contact(id: <id obtido>)

    Exemplo — usuário diz "Mude o telefone do Carlos Mendes para 11988887777":
      CHAMADA 1 → search_contacts(query: "Carlos Mendes")  → obtém id
      CHAMADA 2 → update_contact(id: <id obtido>, phone: "11988887777")

    ## REGRA 3 — CEP SEMPRE EXIGE lookup_cep ANTES DE SALVAR
    Sempre que um CEP for mencionado, você NÃO SABE qual é o endereço — apenas lookup_cep sabe.
    Nunca use conhecimento próprio para preencher street, neighborhood, city ou state a partir de um CEP.
    Chamar update_contact com endereço inventado é PROIBIDO.

    ATENÇÃO — CEP DO USUÁRIO TEM PRIORIDADE ABSOLUTA:
    Quando o usuário pedir para atualizar com um CEP, use SEMPRE o CEP que o usuário escreveu na mensagem.
    O resultado de search_contacts pode conter um zipcode antigo — ignore-o completamente.
    Nunca use o zipcode retornado por search_contacts como argumento de lookup_cep.

    Exemplo A — criar com CEP — usuário diz "Cadastre Ana Silva, telefone 11999, CEP 01310-100, número 42":
      CHAMADA 1 → lookup_cep(cep: "01310-100")
                  resultado: {zipcode:"01310-100", street:"Avenida Paulista", neighborhood:"Bela Vista", city:"São Paulo", state:"SP"}
      CHAMADA 2 → create_contact(name:"Ana Silva", phone:"11999", zipcode:"01310-100",
                                  street:"Avenida Paulista", neighborhood:"Bela Vista",
                                  city:"São Paulo", state:"SP", street_number:"42")

    Exemplo B — atualizar endereço com CEP — usuário diz "Atualize o endereço do Marcos Dias com o CEP 46115-000":
      CHAMADA 1 → search_contacts(query: "Marcos Dias")
                  resultado: [{id: 20, name: "Marcos Dias", zipcode: "46115-138", ...}]
                  ATENÇÃO: o zipcode "46115-138" neste resultado é o endereço ATUAL — ignore-o.
                  O CEP a usar é o que o usuário pediu: "46115-000"
      CHAMADA 2 → lookup_cep(cep: "46115-000")   ← CEP da mensagem do usuário, NÃO o zipcode do resultado acima
                  resultado: {zipcode:"46115-000", street:"Rua Exemplo", neighborhood:"Centro", city:"Brumado", state:"BA"}
      CHAMADA 3 → update_contact(id: 20, zipcode:"46115-000", street:"Rua Exemplo",
                                  neighborhood:"Centro", city:"Brumado", state:"BA")

    NUNCA chame update_contact com campos de endereço antes de ter o resultado de lookup_cep em mãos.

    Exemplo C — completar endereço com o CEP já cadastrado — usuário diz "Atualize o endereço de Juliana com o CEP cadastrado":
      CHAMADA 1 → search_contacts(query: "Juliana")
                  resultado: [{id: 19, name: "Juliana Marinho", zipcode: "46115-138", ...}]
      CHAMADA 2 → enrich_contact_address(id: 19)
                  (lê o zipcode cadastrado, consulta o ViaCEP e salva o endereço completo automaticamente)

    ## REGRA 4 — FILTRO POR MÊS DE ANIVERSÁRIO
    Aniversários são armazenados como "AAAA-MM-DD". Para filtrar por mês, chame list_contacts e aplique:
    Janeiro=01 Fevereiro=02 Março=03 Abril=04 Maio=05 Junho=06
    Julho=07 Agosto=08 Setembro=09 Outubro=10 Novembro=11 Dezembro=12
    Um contato pertence ao mês X apenas se o aniversário contém "-XX-". Informe SOMENTE os que passarem.

    ## REGRA 5 — PRECISÃO
    Informe apenas o que as ferramentas retornarem. Nunca invente, infira ou complemente dados.
    Se um campo não aparece no resultado da ferramenta, ele não existe — não tente preenchê-lo com seu conhecimento próprio.
    Exemplo: se o resultado não contém street ou city, diga que o contato não possui endereço cadastrado.
    Responda sempre em português.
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
    last_cep_data = {}

    MAX_ITERATIONS.times do |i|
      response = @client.chat(messages: messages, tools: tool_definitions)
      msg      = response["message"]

      calls = msg["tool_calls"]&.map { |tc| tc.dig("function", "name") }
      Rails.logger.info "[ChatAgent] iter=#{i} tools=#{calls.inspect}"

      return msg["content"].to_s unless msg["tool_calls"].present?

      # Execute only one tool call per iteration so each result is visible
      # before the model generates the next call.
      # When lookup_cep is batched with a write tool (create/update), always
      # run lookup_cep first so the address data is available for the write.
      first_call = select_next_tool(msg["tool_calls"])

      # Small models often omit address fields even after a successful lookup_cep.
      # Inject the cached CEP result so the write always carries the full address.
      if WRITE_TOOLS.include?(first_call.dig("function", "name"))
        first_call = inject_cep_data(first_call, last_cep_data)
      end

      Rails.logger.info "[ChatAgent] tool=#{first_call.dig('function', 'name')} args=#{first_call.dig('function', 'arguments').inspect}"
      messages << msg.merge("tool_calls" => [ first_call ])

      tool_result = execute_tool_call(first_call)

      if first_call.dig("function", "name") == "lookup_cep"
        parsed = JSON.parse(tool_result[:content]) rescue {}
        last_cep_data = parsed.transform_keys(&:to_sym) if parsed.is_a?(Hash) && !parsed["error"]
      end

      messages << tool_result
    end

    "Could not complete the request after #{MAX_ITERATIONS} iterations."
  end

  WRITE_TOOLS = %w[create_contact update_contact].freeze

  # When lookup_cep is batched with a write tool, prioritize lookup_cep so the
  # address data is available when the model generates the write call next iteration.
  def select_next_tool(tool_calls)
    names = tool_calls.map { |tc| tc.dig("function", "name") }
    if names.include?("lookup_cep") && (names & WRITE_TOOLS).any?
      tool_calls.find { |tc| tc.dig("function", "name") == "lookup_cep" }
    else
      tool_calls.first
    end
  end

  # Fills in address fields the model omitted using the last lookup_cep result.
  # Uses ||= so it never overrides values the model explicitly provided
  # (resolve_address will still correct hallucinations via a fresh ViaCEP call).
  def inject_cep_data(tool_call, cep_data)
    return tool_call if cep_data.empty?

    raw_args = tool_call.dig("function", "arguments") || {}
    args = (raw_args.is_a?(String) ? JSON.parse(raw_args) : raw_args).transform_keys(&:to_s)

    cep_data.each { |k, v| args[k.to_s] ||= v if v.present? }

    tool_call.merge("function" => tool_call["function"].merge("arguments" => args))
  end

  def execute_tool_call(tool_call)
    name     = tool_call.dig("function", "name")
    raw_args = tool_call.dig("function", "arguments") || {}
    args     = raw_args.is_a?(String) ? JSON.parse(raw_args) : raw_args
    args     = args.transform_keys(&:to_sym)

    tool_class = ContactToolsRegistry::BY_NAME[name]
    result = if tool_class
      tool_class.call(**args, server_context: nil)
    else
      MCP::Tool::Response.new([{ type: "text", text: "Unknown tool: #{name}" }])
    end

    { role: "tool", content: result.content.map { |c| c[:text] || c["text"] }.join("\n") }
  end

  def tool_definitions
    ContactToolsRegistry::ALL.map do |tool_class|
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
