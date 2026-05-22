# bin/verify_pundit.rb
ENV['RAILS_ENV'] ||= 'development'
require_relative '../config/environment'

puts "=== Iniciando Verificação de Pundit (Policies) ==="

# Setup Users
admin = User.find_or_create_by!(email: "admin_pundit@test.com") { |u| u.name="Admin"; u.password="12345678"; u.role=:admin }
staff = User.find_or_create_by!(email: "staff_pundit@test.com") { |u| u.name="Staff"; u.password="12345678"; u.role=:employee }
customer_user = User.find_or_create_by!(email: "cust_pundit@test.com") { |u| u.name="Cust"; u.password="12345678"; u.role=:customer }
Customer.find_or_create_by!(user: customer_user, name: "Cust Profile", email: "cust_pundit@test.com")

# 1. Test Headless Policies (Namespace Protection)
puts "\n1. Testando Headless Policies (Namespaces)"

# Admin Access
puts "- AdminAccessPolicy:"
raise "Admin deve acessar Admin" unless AdminAccessPolicy.new(admin, :admin_access).access?
raise "Staff NÃO deve acessar Admin" if AdminAccessPolicy.new(staff, :admin_access).access?
raise "Customer NÃO deve acessar Admin" if AdminAccessPolicy.new(customer_user, :admin_access).access?
puts "  [OK] Isolamento de Admin verificado."

# Staff Access
puts "- StaffAccessPolicy:"
raise "Admin deve acessar Staff" unless StaffAccessPolicy.new(admin, :staff_access).access?
raise "Staff deve acessar Staff" unless StaffAccessPolicy.new(staff, :staff_access).access?
raise "Customer NÃO deve acessar Staff" if StaffAccessPolicy.new(customer_user, :staff_access).access?
puts "  [OK] Isolamento de Staff verificado."

# Portal Access
puts "- PortalAccessPolicy:"
raise "Customer deve acessar Portal" unless PortalAccessPolicy.new(customer_user, :portal_access).access?
raise "Admin (sem perfil customer) NÃO deve acessar Portal" if PortalAccessPolicy.new(admin, :portal_access).access?
puts "  [OK] Acesso ao Portal verificado."

# 2. Test Product Policy
puts "\n2. Testando ProductPolicy"
product = Product.create!(name: "Pundit Prod", price: 10, category: Category.first || Category.create!(name: "Test"))

# Admin Actions
policy = ProductPolicy.new(admin, product)
raise "Admin deve poder criar/editar produtos" unless policy.create? && policy.update? && policy.destroy?
raise "Admin deve poder ajustar estoque" unless policy.adjust_stock?

# Staff Actions
policy = ProductPolicy.new(staff, product)
raise "Staff NÃO deve criar produtos" if policy.create?
raise "Staff NÃO deve ajustar estoque" if policy.adjust_stock?
raise "Staff deve poder ver produto" unless policy.show?

# Customer Actions
policy = ProductPolicy.new(customer_user, product)
raise "Customer NÃO deve editar produto" if policy.update?
puts "  [OK] Políticas de Produto verificadas."

# 3. Test Sale Policy
puts "\n3. Testando SalePolicy"
sale = Sale.new(user: staff, customer: customer_user.customer)

# Admin
policy = SalePolicy.new(admin, sale)
raise "Admin deve poder cancelar venda" unless policy.cancel?

# Staff
policy = SalePolicy.new(staff, sale)
raise "Staff deve poder criar venda" unless policy.create?
raise "Staff NÃO deve cancelar venda (regra padrão)" if policy.cancel?

# Customer
policy = SalePolicy.new(customer_user, sale)
raise "Customer deve poder criar venda (via portal)" unless policy.create?
raise "Customer NÃO deve confirmar pagamento" if policy.confirm_payment?

puts "  [OK] Políticas de Venda verificadas."

puts "\n=== SUCESSO! Todas as políticas Pundit verificadas. ==="
