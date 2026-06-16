class CreateContacts < ActiveRecord::Migration[8.0]
  def change
    create_table :contacts do |t|
      t.string :name
      t.string :phone
      t.date :birthday

      t.timestamps
    end
  end
end
