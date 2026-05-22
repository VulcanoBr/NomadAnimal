class CreateServicesAndAppointments < ActiveRecord::Migration[8.1]
  def change
    create_table :services do |t|
      t.string :name, null: true
      t.text :description
      t.decimal :price, precision: 10, scale: 2, null: false
      t.integer :duration_minutes, default: 30
      t.boolean :active, default: true
      t.string :service_type, null:false, default: "grooming"
      t.timestamps
    end

    create_table :appointments do |t|
      t.references :customer, null: false, foreign_key: true
      t.references :pet,      null: false, foreign_key: true
      t.references :service,  null: false, foreign_key: true
      t.references :employee, null: true, foreign_key: { to_table: :users }
      t.datetime :starts_at,  null: false
      t.datetime :ends_at,    null: true
      t.integer :status,      default: 0 # scheduled, confirmed, in_progress, completed, cancelled
      t.decimal :total_price, precision: 10, scale: 2
      t.datetime :cancelled_at
      t.string :cancellation_reason
      t.string :cancelled_by
      t.datetime :completed_at
      t.string :completed_by
      t.timestamps
    end
  end
end
