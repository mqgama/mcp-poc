Contact.destroy_all

Contact.create!([
  { name: "Ana Lima",       phone: "(11) 98765-4321", birthday: "1985-03-22" },
  { name: "Carlos Mendes",  phone: "(21) 99123-4567", birthday: "1990-07-10" },
  { name: "Fernanda Costa", phone: "(31) 97654-3210", birthday: "1992-11-05" },
  { name: "João Pereira",   phone: "(41) 96543-2109", birthday: "1978-01-30" },
  { name: "Maria Souza",    phone: "(51) 95432-1098", birthday: "1995-08-18" }
])

puts "Criados #{Contact.count} contatos."
