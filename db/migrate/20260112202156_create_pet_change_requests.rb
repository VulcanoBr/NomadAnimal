# db/migrate/20240101000011_create_pet_change_requests.rb
class CreatePetChangeRequests < ActiveRecord::Migration[8.1]
  def change
    create_table :pet_change_requests do |t|
      t.references :pet, null: false, foreign_key: true
      t.references :customer, null: false, foreign_key: true
      t.references :processed_by, foreign_key: { to_table: :users }
      
      t.integer :request_type, null: false # enum: update, death, transfer
      t.integer :status, default: 0        # enum: pending, approved, rejected
      t.jsonb :proposed_changes, default: {} # Armazena os novos dados (ex: peso, nome)
      t.text :admin_notes
      
      t.datetime :processed_at
      t.timestamps
    end
  end
end