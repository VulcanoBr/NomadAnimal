# app/models/stock_movement.rb
class StockMovement < ApplicationRecord
  belongs_to :product
  belongs_to :user

  enum :movement_type, { 
    sale: 0,           # Saída por venda
    restock: 1,        # Entrada por compra/fornecedor
    manual_adjustment: 2, # Ajuste de inventário
    loss: 3,           # Perda/Roubo/Vencimento
    return: 4          # Devolução de cliente
  }

  validates :quantity, presence: true
  validates :movement_type, presence: true
end