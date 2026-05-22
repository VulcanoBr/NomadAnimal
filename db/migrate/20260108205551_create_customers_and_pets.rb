class CreateCustomersAndPets < ActiveRecord::Migration[8.1]
  def change
    create_table :customers do |t|
      t.references :user, foreign_key: true # Opcional: nem todo cliente tem login
      t.string :name, null: false
      t.string :cpf,  index: { unique: true }
      t.string :email, null: false
      t.string :phone
      t.string :zip_code
      t.string :street
      t.string :number
      t.string :complement
      t.string :neighborhood
      t.string :city
      t.string :state
      t.boolean :active, default: true   
      t.timestamps
    end

    create_table :pets do |t|
      t.references :customer, null: false, foreign_key: true
      t.string :name, null: false
      t.string :species # ex: Cão, Gato
      t.string :breed   # Raça
      t.date :birth_date
      t.decimal :weight, precision: 5, scale: 2
      t.integer :gender, default: 0 # male, female
      t.text :observations
      t.timestamps
    end
  end
end