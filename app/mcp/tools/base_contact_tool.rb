class BaseContactTool < MCP::Tool
  ADDRESS_PROPERTIES = {
    zipcode:       { type: "string", description: "Brazilian CEP, e.g. '01001-000'. Only pass this after calling lookup_cep." },
    street:        { type: "string", description: "Street name. Copy from lookup_cep result." },
    street_number: { type: "string", description: "House or apartment number. Must come from the user." },
    complement:    { type: "string", description: "Complement, e.g. 'Apto 42'. Optional." },
    neighborhood:  { type: "string", description: "Neighborhood. Copy from lookup_cep result." },
    city:          { type: "string", description: "City. Copy from lookup_cep result." },
    state:         { type: "string", description: "2-letter state code. Copy from lookup_cep result." }
  }.freeze

  def self.contacts_scope
    Current.user.contacts
  end

  # Called by create_contact and update_contact.
  # Whenever a zipcode is present, ViaCEP is authoritative for street/neighborhood/city/state.
  # This prevents the model from persisting hallucinated address fields.
  def self.resolve_address(address)
    zipcode = address[:zipcode].to_s.gsub(/\D/, "")
    return address if zipcode.blank?

    result = ViaCepClient.new.lookup(zipcode)
    return address if result[:error]

    # Keep only user-supplied fields that ViaCEP does not provide
    user_overrides = address.slice(:street_number, :complement).reject { |_, v| v.blank? }
    result.merge(user_overrides)
  end

  def self.serialize_contact(contact)
    result = {
      id:       contact.id,
      name:     contact.name,
      phone:    contact.phone,
      birthday: contact.birthday&.strftime("%Y-%m-%d")
    }

    if contact.street.present? || contact.city.present?
      result.merge!(
        zipcode:       contact.zipcode,
        street:        contact.street,
        street_number: contact.street_number,
        complement:    contact.complement,
        neighborhood:  contact.neighborhood,
        city:          contact.city,
        state:         contact.state
      )
    end

    result.reject { |_, v| v.blank? }
  end
end
