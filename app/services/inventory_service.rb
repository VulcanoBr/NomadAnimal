class InventoryService
  class InventoryError < StandardError; end

  # quantity: signed integer (negative for removal, positive for addition)
  def self.adjust!(product:, quantity:, type:, user:, reason: nil)
    new(product, user).adjust!(quantity, type, reason)
  end

  def initialize(product, user)
    @product = product
    @user = user
  end

  def adjust!(quantity, type, reason)
    raise InventoryError, "Quantidade não pode ser zero" if quantity.zero?

    ActiveRecord::Base.transaction do
      @product.with_lock do
        # Validate sufficiency if removing
        if quantity < 0 && @product.stock_quantity + quantity < 0
          raise InventoryError, "Estoque insuficiente para operação. Atual: #{@product.stock_quantity}, Ajuste: #{quantity}"
        end

        @product.stock_quantity += quantity
        @product.save!

        StockMovement.create!(
          product: @product,
          quantity: quantity, # Positive or negative
          movement_type: type,
          user: @user,
          note: reason
        )
      end
    end
  rescue ActiveRecord::RecordInvalid => e
    raise InventoryError, "Erro ao atualizar estoque: #{e.message}"
  end
end
