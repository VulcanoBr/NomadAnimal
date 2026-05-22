class SaleService
  class SaleError < StandardError; end

  def self.create_from_cart(customer:, cart:, user:)
    new.create_from_cart(customer, cart, user)
  end

  def self.create_direct_sale(sale_params:, user:, payment_method:)
    new.create_direct_sale(sale_params, user, payment_method)
  end

  def self.confirm_payment!(sale:, user:, payment_method:)
    new.confirm_payment!(sale, user, payment_method)
  end

  def self.void!(sale:, user:, reason:)
    new.void!(sale, user, reason)
  end

  def create_from_cart(customer, cart, user)
    ActiveRecord::Base.transaction do
      sale_user = user || default_admin_user
      
      sale = Sale.new(
        customer: customer,
        user: sale_user,
        status: :pending,
        total_amount: 0
      )

      cart.each do |product_id, quantity|
        product = Product.find(product_id)
        sale.sale_items.build(
          itemable: product,
          quantity: quantity,
          unit_price: product.price
        )
      end

      calculate_total(sale)
      
      sale.save!
      
      process_inventory_removal!(sale)
      
      sale
    end
  rescue ActiveRecord::RecordInvalid, InventoryService::InventoryError => e
    raise SaleError, e.message
  end

  def create_direct_sale(sale_params, user, payment_method)
    ActiveRecord::Base.transaction do
      sale = Sale.new(sale_params)
      sale.user = user
      sale.status = :paid # Vendas diretas já nascem pagas
      
      calculate_total(sale)
      
      sale.save!
      
      process_inventory_removal!(sale)
      create_financial_entry(sale, payment_method, user)
      
      sale
    end
  rescue ActiveRecord::RecordInvalid, InventoryService::InventoryError => e
    raise SaleError, e.message
  end

  def confirm_payment!(sale, user, payment_method)
    raise SaleError, "Venda não está pendente" unless sale.pending?

    ActiveRecord::Base.transaction do
      sale.paid!
      create_financial_entry(sale, payment_method, user)
    end
  rescue ActiveRecord::RecordInvalid => e
    raise SaleError, e.message
  end

  def void!(sale, user, reason)
    raise SaleError, "Venda já cancelada" if sale.cancelled?

    ActiveRecord::Base.transaction do
      # 1. Revert Inventory
      sale.sale_items.each do |item|
        if item.itemable_type == 'Product'
          InventoryService.adjust!(
            product: item.itemable,
            quantity: item.quantity, # Add back (positive)
            type: :return,
            user: user,
            reason: "Estorno Venda ##{sale.id}: #{reason}"
          )
        end
      end

      # 2. Refund Transaction
      FinancialTransaction.create!(
        amount: sale.total_amount,
        user: user,
        transaction_type: :expense, 
        payment_method: :cash, # Default to cash for refund for now
        description: "Estorno de Venda ##{sale.id}",
        paid_at: Time.current,
        sale: sale
      )

      # 3. Update Status
      sale.update!(
        status: :cancelled,
        cancelled_by: user.id.to_s, # Storage as string in original schema?
        cancelled_at: Time.current
      )
    end
  rescue ActiveRecord::RecordInvalid, InventoryService::InventoryError => e
    raise SaleError, e.message
  end

  private

  def calculate_total(sale)
    subtotal = sale.sale_items.sum { |item| item.quantity * item.unit_price }
    sale.total_amount = subtotal - (sale.discount_amount || 0)
  end

  def process_inventory_removal!(sale)
    sale.sale_items.each do |item|
      if item.itemable_type == 'Product'
        # Removing from stock = negative quantity
        InventoryService.adjust!(
          product: item.itemable,
          quantity: -item.quantity, 
          type: :sale,
          user: sale.user,
          reason: "Venda ##{sale.id}"
        )
      end
    end
  end
  
  def create_financial_entry(sale, method, user)
    FinancialTransaction.create!(
      sale: sale,
      user: user,
      amount: sale.total_amount,
      transaction_type: :income,
      payment_method: method,
      description: "Venda ##{sale.id} - #{sale.customer&.name || 'Consumidor Final'}",
      paid_at: Time.current
    )
  end

  def default_admin_user
    User.find_by(role: :admin) || raise(SaleError, "Nenhum administrador encontrado para atribuir a venda")
  end
end
