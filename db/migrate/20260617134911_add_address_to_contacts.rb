class AddAddressToContacts < ActiveRecord::Migration[8.0]
  def change
    add_column :contacts, :zipcode, :string
    add_column :contacts, :street, :string
    add_column :contacts, :street_number, :string
    add_column :contacts, :complement, :string
    add_column :contacts, :neighborhood, :string
    add_column :contacts, :city, :string
    add_column :contacts, :state, :string
  end
end
