class CreateProductsAndSales < ActiveRecord::Migration[8.1]
  def change
    

    create_table :products do |t|
      t.references :category, null: false, foreign_key: true
      t.string :name,  null: false
      t.string :brand
      t.string :description
      t.string :sku,   index: { unique: true }
      t.decimal :price, precision: 10, scale: 2, null: false
      t.integer :stock_quantity, default: 0
      t.integer :min_stock_level, default: 5
      t.boolean :active, default: true
      t.timestamps
    end

    create_table :sales do |t|
      t.references :customer, foreign_key: true
      t.references :user, null: false, foreign_key: true # Vendedor
      t.references :appointment, foreign_key: true
      t.decimal :total_amount, precision: 10, scale: 2, default: 0
      t.decimal :discount_amount, precision: 10, scale: 2, default: 0
      t.integer :status, default: 0 # pending, paid, cancelled
      t.datetime :cancelled_at
      t.string :cancelled_by
      t.datetime :refunded_at
      t.string :refunded_by
      t.timestamps
    end

    create_table :sale_items do |t|
      t.references :sale, null: false, foreign_key: true
      t.references :itemable, polymorphic: true, null: false # Produto ou Serviço
      t.integer :quantity, default: 1
      t.decimal :unit_price, precision: 10, scale: 2
      t.timestamps
    end

    add_reference :appointments, :sale, foreign_key: true, null: true
  end
end