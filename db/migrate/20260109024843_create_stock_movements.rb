# db/migrate/20240101000009_create_stock_movements.rb
class CreateStockMovements < ActiveRecord::Migration[8.1]
  def change
    create_table :stock_movements do |t|
      t.references :product, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true # Quem realizou a mudança
      t.integer :quantity, null: false # Positivo para entrada, negativo para saída
      t.integer :movement_type, null: false # enum: venda, compra, ajuste, perda
      t.string :note # Motivo (ex: "Produto vencido", "Compra com fornecedor X")
      t.timestamps
    end
  end
end