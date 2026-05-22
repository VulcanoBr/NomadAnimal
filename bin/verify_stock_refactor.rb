# bin/verify_stock_refactor.rb
ENV['RAILS_ENV'] ||= 'development'
require_relative '../config/environment'

puts "=== Iniciando Verificação de Refatoração de Estoque/Vendas ==="

admin = User.find_by(role: :admin) || User.create!(
  name: "Admin Tester", 
  email: "admin_test_#{Time.now.to_i}@example.com", 
  password: "password123", 
  role: :admin
)

category = Category.first || Category.create!(name: "General")

puts "\n1. Testando InventoryService (Ajuste Manual)"
product = Product.create!(
  name: "Test Product #{Time.now.to_i}", 
  price: 100.0, 
  stock_quantity: 10, 
  category: category,
  sku: "SKU-#{Time.now.to_i}"
)
puts "Produto criado com estoque: #{product.stock_quantity}"

InventoryService.adjust!(
  product: product, 
  quantity: 5, 
  type: :manual_adjustment, 
  user: admin, 
  reason: "Teste Ajuste"
)

product.reload
puts "Estoque após adicionar 5: #{product.stock_quantity}"
raise "Erro: Estoque deveria ser 15" unless product.stock_quantity == 15

movement = StockMovement.last
puts "Movimento criado: #{movement.movement_type}, Qty: #{movement.quantity}"
raise "Erro: Movimento incorreto" unless movement.quantity == 5 && movement.product == product

puts "\n2. Testando SaleService (Portal - Carrinho)"
customer = Customer.first || Customer.create!(name: "Cust", email: "cust@example.com", user: admin) # link usage just for test
cart = { product.id => 2 }

sale = SaleService.create_from_cart(customer: customer, cart: cart, user: nil)
puts "Venda Criada via Carrinho: ##{sale.id}, Total: #{sale.total_amount}"

product.reload
puts "Estoque após venda de 2: #{product.stock_quantity}"
raise "Erro: Estoque deveria ser 13" unless product.stock_quantity == 13

movement = StockMovement.where(product: product).last
puts "Movimento de venda: #{movement.movement_type}, Qty: #{movement.quantity}"
raise "Erro: Movimento de venda incorreto" unless movement.quantity == -2

puts "\n3. Testando SaleService (Void/Cancelamento)"
SaleService.void!(sale: sale, user: admin, reason: "Teste Cancelamento")
sale.reload
puts "Status da venda: #{sale.status}"
raise "Erro: Venda não cancelada" unless sale.cancelled?

product.reload
puts "Estoque após cancelamento: #{product.stock_quantity}"
raise "Erro: Estoque deveria voltar a 15" unless product.stock_quantity == 15

movement = StockMovement.where(product: product).last
puts "Movimento de estorno: #{movement.movement_type}, Qty: #{movement.quantity}"
raise "Erro: Movimento de estorno incorreto" unless movement.quantity == 2

puts "\n4. Testando SaleService (Venda Direta - Admin)"
params = {
  customer_id: customer.id,
  sale_items_attributes: [
    { itemable_id: product.id, itemable_type: 'Product', quantity: 1, unit_price: product.price }
  ]
}

direct_sale = SaleService.create_direct_sale(
  sale_params: params, 
  user: admin, 
  payment_method: :cash
)
puts "Venda Direta Criada: ##{direct_sale.id}, Status: #{direct_sale.status}"
raise "Erro: Venda direta deve ser paga" unless direct_sale.paid?

product.reload
puts "Estoque após venda direta de 1: #{product.stock_quantity}"
raise "Erro: Estoque deveria ser 14" unless product.stock_quantity == 14

fin_entry = FinancialTransaction.where(sale: direct_sale).last
puts "Transação Financeira: #{fin_entry.amount}, Tipo: #{fin_entry.transaction_type}"
raise "Erro: Transação financeira ausente" unless fin_entry.present?

puts "\n=== SUCESSO! Refatoração Verificada. ==="
