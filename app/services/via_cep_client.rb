require "net/http"

class ViaCepClient
  BASE_URL     = "https://viacep.com.br/ws/%s/json/"
  READ_TIMEOUT = 10

  def lookup(cep)
    clean = cep.to_s.gsub(/\D/, "")
    return { error: "CEP deve ter 8 dígitos" } unless clean.length == 8

    uri      = URI(BASE_URL % clean)
    http     = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl     = true
    http.read_timeout = READ_TIMEOUT

    response = http.get(uri.request_uri)
    data     = JSON.parse(response.body)

    return { error: "CEP não encontrado" } if data["erro"]

    {
      zipcode:      data["cep"],
      street:       data["logradouro"].presence,
      complement:   data["complemento"].presence,
      neighborhood: data["bairro"].presence,
      city:         data["localidade"],
      state:        data["uf"]
    }.compact
  rescue => e
    { error: "Falha ao consultar ViaCEP: #{e.message}" }
  end
end
