unless Rails.env.development?
  puts "Seeds de desenvolvimento ignorados em #{Rails.env}."
  return
end

Contact.destroy_all
User.destroy_all

dev_user = User.create!(
  name:    "Dev User",
  email:   "dev@agenda-mcp.local",
  api_key: "dev-api-key-insecure"
)

puts "Usuário de dev criado:"
puts "  email:   #{dev_user.email}"
puts "  api_key: #{dev_user.api_key}"

dev_user.contacts.create!([
  {
    name: "Ana Lima", phone: "(11) 98765-4321", birthday: "1985-03-22",
    zipcode: "01310-100", street: "Avenida Paulista", street_number: "1578",
    complement: "Apto 42", neighborhood: "Bela Vista", city: "São Paulo", state: "SP"
  },
  {
    name: "Carlos Mendes", phone: "(21) 99123-4567", birthday: "1990-07-10",
    zipcode: "22041-001", street: "Avenida Atlântica", street_number: "3880",
    neighborhood: "Copacabana", city: "Rio de Janeiro", state: "RJ"
  },
  {
    name: "Fernanda Costa", phone: "(31) 97654-3210", birthday: "1992-11-05",
    zipcode: "30140-110", street: "Avenida Afonso Pena", street_number: "1500",
    complement: "Sala 301", neighborhood: "Centro", city: "Belo Horizonte", state: "MG"
  },
  {
    name: "João Pereira", phone: "(41) 96543-2109", birthday: "1978-01-30"
  },
  {
    name: "Maria Souza", phone: "(51) 95432-1098", birthday: "1995-08-18",
    zipcode: "90010-150", street: "Rua dos Andradas", street_number: "736",
    neighborhood: "Centro Histórico", city: "Porto Alegre", state: "RS"
  }
])

puts "Criados #{Contact.count} contatos para #{dev_user.email}."
