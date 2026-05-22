# db/seeds.rb

puts "--- Iniciando o Seed Massivo do NomadeAnimal ---"

# =========================================================
# 1. Limpeza do Banco (ordem de dependência)
# =========================================================
puts "Limpando dados antigos..."
[
  FinancialTransaction, StockMovement, SaleItem, Sale, Appointment, MedicalRecord,
  ServiceExpertise, Product, Category, Service, Pet, Customer, Session, User
].each(&:delete_all)

# =========================================================
# 2. Usuários Administrativos e Operacionais
# =========================================================
puts "Criando equipe operacional..."

admin = User.create!(
  email: "admin@nomadeanimal.com",
  password: "password123",
  password_confirmation: "password123",
  role: :admin,
  verified: true
)

vet = User.create!(
  email: "ana.vet@nomadeanimal.com",
  password: "password123",
  password_confirmation: "password123",
  role: :employee,
  verified: true
)

groomer = User.create!(
  email: "joao.banho@nomadeanimal.com",
  password: "password123",
  password_confirmation: "password123",
  role: :employee,
  verified: true
)

# =========================================================
# 3. Categorias
# =========================================================
puts "Criando categorias..."
categories_data = [
  { name: 'Ração e Alimentação', description: 'Rações, petiscos e suplementos' },
  { name: 'Higiene e Beleza', description: 'Shampoos, condicionadores e produtos de limpeza' },
  { name: 'Brinquedos', description: 'Brinquedos e entretenimento' },
  { name: 'Acessórios', description: 'Coleiras, guias, roupas e acessórios' },
  { name: 'Camas e Casinhas', description: 'Camas, casinhas e transportadoras' },
  { name: 'Medicamentos', description: 'Medicamentos e produtos veterinários' },
  { name: 'Comedouros e Bebedouros', description: 'Tigelas, comedouros e bebedouros' },
  { name: 'Areia Sanitária', description: 'Areias sanitárias para gatos' }
]

# Criamos as categorias e as armazenamos num hash para fácil acesso
categories = []
categories_data.each do |category|
  categories <<  Category.create!(
    name: category[:name],
    description: category[:description],
    active: true
  )
end


# =========================================================
# 4. Produtos
# =========================================================
puts "Populando produtos e estoque..."
products_data = [
  # Ração e Alimentação
  { name: 'Ração Premium Cães Adultos 15kg', category: categories[0], brand: 'Royal Canin', description: 'Ração completa para cães adultos', price: 280.00, stock: 50, min_stock: 10, sku: 'RAC-PRM-CAO-15' },
  { name: 'Ração Premium Cães Filhotes 15kg', category: categories[0], brand: 'Royal Canin', description: 'Ração para filhotes até 12 meses', price: 295.00, stock: 40, min_stock: 10, sku: 'RAC-PRM-FIL-15' },
  { name: 'Ração Premium Gatos Adultos 10kg', category: categories[0], brand: 'Royal Canin', description: 'Ração completa para gatos adultos', price: 240.00, stock: 35, min_stock: 10, sku: 'RAC-PRM-GAT-10' },
  { name: 'Ração Premium Gatos Filhotes 7.5kg', category: categories[0], brand: 'Royal Canin', description: 'Ração para filhotes de gato', price: 195.00, stock: 30, min_stock: 8, sku: 'RAC-PRM-GAF-75' },
  { name: 'Ração Super Premium Cães 15kg', category: categories[0], brand: 'Premier', description: 'Ração super premium', price: 310.00, stock: 25, min_stock: 8, sku: 'RAC-SPR-CAO-15' },
  { name: 'Petisco Natural para Cães 500g', category: categories[0], brand: 'DogShow', description: 'Petisco 100% natural', price: 35.00, stock: 80, min_stock: 20, sku: 'PET-NAT-CAO-500' },
  { name: 'Sachê Premium Gatos 85g (Caixa c/ 12)', category: categories[0], brand: 'Whiskas', description: 'Alimento úmido para gatos', price: 45.00, stock: 100, min_stock: 25, sku: 'SAC-WHI-GAT-85' },
  { name: 'Suplemento Vitamínico', category: categories[0], brand: 'Vetnil', description: 'Complexo vitamínico completo', price: 85.00, stock: 40, min_stock: 10, sku: 'SUP-VIT-001' },
  # Higiene e Beleza
  { name: 'Shampoo Hipoalergênico 500ml', category: categories[1], brand: 'PetClean', description: 'Shampoo para peles sensíveis', price: 42.00, stock: 60, min_stock: 15, sku: 'SHA-HIP-500' },
  { name: 'Shampoo Antipulgas 500ml', category: categories[1], brand: 'PetClean', description: 'Shampoo com ação antipulgas', price: 48.00, stock: 55, min_stock: 15, sku: 'SHA-ANT-500' },
  { name: 'Condicionador Premium 500ml', category: categories[1], brand: 'PetClean', description: 'Condicionador hidratante', price: 45.00, stock: 50, min_stock: 12, sku: 'CON-PRM-500' },
  { name: 'Perfume Colônia 120ml', category: categories[1], brand: 'PetFresh', description: 'Perfume suave para pets', price: 38.00, stock: 70, min_stock: 18, sku: 'PER-COL-120' },
  { name: 'Escova de Pelos', category: categories[1], brand: 'PetGrooming', description: 'Escova para remover pelos mortos', price: 28.00, stock: 45, min_stock: 12, sku: 'ESC-PEL-001' },
  { name: 'Cortador de Unhas Profissional', category: categories[1], brand: 'PetGrooming', description: 'Cortador de unhas premium', price: 55.00, stock: 35, min_stock: 10, sku: 'COR-UNH-PRO' },
  # Brinquedos
  { name: 'Bola de Borracha Grande', category: categories[2], brand: 'PetBall', description: 'Bola resistente para cães', price: 25.00, stock: 120, min_stock: 30, sku: 'BRI-BOL-GRD' },
  { name: 'Bola de Borracha Pequena', category: categories[2], brand: 'PetBall', description: 'Bola para cães pequenos', price: 18.00, stock: 100, min_stock: 25, sku: 'BRI-BOL-PEQ' },
  { name: 'Corda para Cães', category: categories[2], brand: 'PlayDog', description: 'Corda resistente para brincadeiras', price: 22.00, stock: 85, min_stock: 20, sku: 'BRI-COR-001' },
  { name: 'Arranhador para Gatos Torre', category: categories[2], brand: 'CatPlay', description: 'Arranhador torre com 3 andares', price: 180.00, stock: 15, min_stock: 5, sku: 'ARR-TOR-003' },
  { name: 'Varinha com Pena para Gatos', category: categories[2], brand: 'CatPlay', description: 'Brinquedo interativo', price: 15.00, stock: 90, min_stock: 25, sku: 'BRI-VAR-PEN' },
  { name: 'Ratinho de Pelúcia', category: categories[2], brand: 'CatPlay', description: 'Ratinho com catnip', price: 12.00, stock: 110, min_stock: 30, sku: 'BRI-RAT-PEL' },
  # Acessórios
  { name: 'Coleira Ajustável Pequena', category: categories[3], brand: 'PetStyle', description: 'Coleira para cães pequenos', price: 35.00, stock: 65, min_stock: 18, sku: 'COL-AJU-PEQ' },
  { name: 'Coleira Ajustável Média', category: categories[3], brand: 'PetStyle', description: 'Coleira para cães médios', price: 42.00, stock: 70, min_stock: 20, sku: 'COL-AJU-MED' },
  { name: 'Coleira Ajustável Grande', category: categories[3], brand: 'PetStyle', description: 'Coleira para cães grandes', price: 48.00, stock: 55, min_stock: 15, sku: 'COL-AJU-GRA' },
  { name: 'Guia Retrátil 5m', category: categories[3], brand: 'Flexi', description: 'Guia retrátil resistente', price: 85.00, stock: 40, min_stock: 12, sku: 'GUI-RET-5M' },
  { name: 'Peitoral Anti-Puxão', category: categories[3], brand: 'PetSafe', description: 'Peitoral educativo', price: 68.00, stock: 45, min_stock: 12, sku: 'PEI-ANT-PUX' },
  { name: 'Roupa para Cães Pequenos', category: categories[3], brand: 'PetFashion', description: 'Roupinha confortável', price: 45.00, stock: 50, min_stock: 15, sku: 'ROU-CAO-PEQ' },
  { name: 'Plaquinha de Identificação', category: categories[3], brand: 'PetID', description: 'Plaquinha personalizável', price: 15.00, stock: 150, min_stock: 40, sku: 'PLA-IDE-001' },
  # Camas e Casinhas
  { name: 'Cama para Cães Pequena', category: categories[4], brand: 'DogComfort', description: 'Cama confortável', price: 95.00, stock: 30, min_stock: 8, sku: 'CAM-CAO-PEQ' },
  { name: 'Cama para Cães Média', category: categories[4], brand: 'DogComfort', description: 'Cama confortável', price: 125.00, stock: 25, min_stock: 8, sku: 'CAM-CAO-MED' },
  { name: 'Cama para Cães Grande', category: categories[4], brand: 'DogComfort', description: 'Cama extra confortável', price: 180.00, stock: 18, min_stock: 5, sku: 'CAM-CAO-GRA' },
  { name: 'Casinha Plástica Média', category: categories[4], brand: 'PetHouse', description: 'Casinha resistente', price: 250.00, stock: 12, min_stock: 4, sku: 'CAS-PLA-MED' },
  { name: 'Caixa de Transporte N1', category: categories[4], brand: 'TravelPet', description: 'Para pets até 6kg', price: 85.00, stock: 35, min_stock: 10, sku: 'CXA-TRA-N1' },
  { name: 'Caixa de Transporte N2', category: categories[4], brand: 'TravelPet', description: 'Para pets até 12kg', price: 125.00, stock: 28, min_stock: 8, sku: 'CXA-TRA-N2' },
  { name: 'Caixa de Transporte N3', category: categories[4], brand: 'TravelPet', description: 'Para pets até 20kg', price: 180.00, stock: 20, min_stock: 6, sku: 'CXA-TRA-N3' },
  # Medicamentos
  { name: 'Antipulgas e Carrapatos P', category: categories[5], brand: 'Bravecto', description: 'Até 4.5kg - 3 meses', price: 120.00, stock: 45, min_stock: 12, sku: 'ANT-BRA-PEQ' },
  { name: 'Antipulgas e Carrapatos M', category: categories[5], brand: 'Bravecto', description: '4.5-10kg - 3 meses', price: 135.00, stock: 50, min_stock: 15, sku: 'ANT-BRA-MED' },
  { name: 'Antipulgas e Carrapatos G', category: categories[5], brand: 'Bravecto', description: '10-20kg - 3 meses', price: 150.00, stock: 42, min_stock: 12, sku: 'ANT-BRA-GRA' },
  { name: 'Vermífugo Cães até 10kg', category: categories[5], brand: 'Drontal', description: 'Vermífugo em comprimido', price: 45.00, stock: 60, min_stock: 18, sku: 'VER-DRO-10' },
  { name: 'Vermífugo Gatos', category: categories[5], brand: 'Drontal', description: 'Vermífugo para gatos', price: 42.00, stock: 55, min_stock: 15, sku: 'VER-DRO-GAT' },
  { name: 'Pomada Cicatrizante', category: categories[5], brand: 'Vetnil', description: 'Pomada para feridas', price: 35.00, stock: 50, min_stock: 15, sku: 'POM-CIC-001' },
  # Comedouros e Bebedouros
  { name: 'Comedouro Inox Pequeno', category: categories[6], brand: 'PetFeeder', description: 'Tigela inox 300ml', price: 28.00, stock: 75, min_stock: 20, sku: 'COM-INO-PEQ' },
  { name: 'Comedouro Inox Médio', category: categories[6], brand: 'PetFeeder', description: 'Tigela inox 700ml', price: 35.00, stock: 70, min_stock: 20, sku: 'COM-INO-MED' },
  { name: 'Comedouro Inox Grande', category: categories[6], brand: 'PetFeeder', description: 'Tigela inox 1500ml', price: 45.00, stock: 60, min_stock: 18, sku: 'COM-INO-GRA' },
  { name: 'Bebedouro Fonte Automático', category: categories[6], brand: 'Fonte Pet', description: 'Bebedouro com filtro', price: 185.00, stock: 22, min_stock: 6, sku: 'BEB-FON-AUT' },
  { name: 'Comedouro Automático', category: categories[6], brand: 'SmartPet', description: 'Comedouro programável', price: 220.00, stock: 18, min_stock: 5, sku: 'COM-AUT-001' },
  # Areia Sanitária
  { name: 'Areia Sanitária 4kg', category: categories[7], brand: 'CatLitter', description: 'Areia higiênica', price: 25.00, stock: 100, min_stock: 25, sku: 'ARE-SAN-4KG' },
  { name: 'Areia Sanitária Premium 4kg', category: categories[7], brand: 'CatLitter Premium', description: 'Areia com controle de odor', price: 38.00, stock: 85, min_stock: 22, sku: 'ARE-PRM-4KG' },
  { name: 'Areia Sanitária Silica 3.6kg', category: categories[7], brand: 'SiliCat', description: 'Areia de silica gel', price: 55.00, stock: 65, min_stock: 18, sku: 'ARE-SIL-36' },
  { name: 'Pá para Areia', category: categories[7], brand: 'CatLitter', description: 'Pá coletora de areia', price: 12.00, stock: 90, min_stock: 25, sku: 'PA-ARE-001' },
  { name: 'Caixa de Areia Fechada', category: categories[7], brand: 'CatHouse', description: 'Caixa sanitária com tampa', price: 95.00, stock: 30, min_stock: 8, sku: 'CXA-ARE-FEC' }
]

 products_data.each do |p_data|
  Product.create!(
    category: p_data[:category],
    name: p_data[:name],
    brand: p_data[:brand],
    description: p_data[:description],
    price: p_data[:price],
    stock_quantity: p_data[:stock],
    min_stock_level: p_data[:min_stock],
    sku: p_data[:sku],
    active: true
  )
end

# =========================================================
# 5. Serviços e Expertise
# =========================================================
puts "Criando serviços e vinculando expertise..."
services_list = [
  { name: 'Banho Simples', description: 'Banho básico com shampoo neutro', service_type: "grooming", price: 40.00, duration: 45 },
  { name: 'Banho Premium', description: 'Banho com produtos premium e hidratação', service_type: "grooming", price: 60.00, duration: 60 },
  { name: 'Tosa Higiênica', description: 'Tosa apenas das regiões higiênicas', service_type: "grooming", price: 50.00, duration: 45 },
  { name: 'Tosa Completa', description: 'Tosa completa com acabamento', service_type: "grooming", price: 90.00, duration: 90 },
  { name: 'Banho e Tosa', description: 'Pacote completo de higiene e beleza', service_type: "grooming", price: 120.00, duration: 120 },
  { name: 'Hidratação', description: 'Hidratação profunda do pelo', service_type: "grooming", price: 70.00, duration: 45 },
  { name: 'Escovação de Pelos', description: 'Escovação completa para remover pelos mortos', service_type: "grooming", price: 35.00, duration: 30 },
  { name: 'Limpeza de Ouvidos', description: 'Limpeza e higienização dos ouvidos', service_type: "grooming", price: 25.00, duration: 20 },
  { name: 'Corte de Unhas', description: 'Corte e lixamento das unhas', service_type: "grooming", price: 20.00, duration: 15 },
  { name: 'Consulta Veterinária', description: 'Consulta geral com veterinário', service_type: "veterinary", price: 150.00, duration: 45 },
  { name: 'Consulta Retorno', description: 'Retorno de consulta veterinária', service_type: "veterinary", price: 80.00, duration: 30 },
  { name: 'Vacinação V8', description: 'Aplicação da vacina V8 (óctupla)', service_type: "veterinary", price: 100.00, duration: 20 },
  { name: 'Vacinação V10', description: 'Aplicação da vacina V10 (déctupla)', service_type: "veterinary", price: 120.00, duration: 20 },
  { name: 'Vacinação Antirrábica', description: 'Aplicação da vacina antirrábica', service_type: "veterinary", price: 80.00, duration: 20 },
  { name: 'Vermifugação', description: 'Aplicação de vermífugo', service_type: "veterinary", price: 60.00, duration: 15 },
  { name: 'Aplicação de Antipulgas', description: 'Aplicação tópica de antipulgas', service_type: "veterinary", price: 70.00, duration: 15 },
  { name: 'Exame de Sangue Completo', description: 'Hemograma completo', service_type: "veterinary", price: 200.00, duration: 30 },
  { name: 'Ultrassom', description: 'Exame de ultrassom', service_type: "veterinary", price: 300.00, duration: 60 },
  { name: 'Raio-X', description: 'Exame de raio-x', service_type: "veterinary", price: 250.00, duration: 45 },
  { name: 'Hospedagem Diária', description: 'Hospedagem por dia com cuidados básicos', service_type: "grooming", price: 80.00, duration: 1440 },
  { name: 'Hospedagem Premium', description: 'Hospedagem premium com atividades', service_type: "grooming", price: 150.00, duration: 1440 },
  { name: 'Day Care', description: 'Cuidados durante o dia com atividades', service_type: "grooming", price: 100.00, duration: 480 }
]

services_list.each do |s_data|
  service = Service.create!(
    name: s_data[:name],
    description: s_data[:description],
    price: s_data[:price],
    duration_minutes: s_data[:duration],
    service_type: s_data[:service_type],
    active: true
  )

  # Atribuição Lógica de Expertise
  if service.name.include?('Banho') || service.name.include?('Tosa') || service.name.include?('Escovação') || service.name.include?('Unhas')
    ServiceExpertise.create!(user: groomer, service: service)
  elsif service.name.include?('Consulta') || service.name.include?('Vacinação') || service.name.include?('Exame') || service.name.include?('Ultrassom')
    ServiceExpertise.create!(user: vet, service: service)
  else
    # Admin ou ambos para serviços gerais/hospedagem
    ServiceExpertise.create!(user: admin, service: service)
  end
end

# =========================================================
# 6. Criação Massiva: 10 Clientes, Pets, Agendamentos e Vendas
# =========================================================
puts "Gerando 10 clientes com histórico de 5 meses..."

names = ["Carlos", "Mariana", "Roberto", "Fernanda", "Ricardo", "Beatriz", "André", "Juliana", "Marcos", "Letícia"]
surnames = ["Silva", "Oliveira", "Santos", "Costa", "Pereira", "Melo", "Almeida", "Nunes", "Barbosa", "Souza"]
cpf = ["835.085.280-14", "076.409.060-75", "926.736.550-93", "855.829.400-30", "658.211.920-64",
        "241.739.520-74", "310.577.630-39", "971.823.190-04", "012.291.730-80", "392.786.210-05"]
cep = ["22290-230", "20943-470", "23092-002", "23020-834", "21932-570", 
        "21515-510", "20972-120", "21862-210", "22793-293", "21515-300"]

10.times do |i|
  full_name = "#{names[i]} #{surnames[i]}"
  email = "cliente#{i+1}@exemplo.com"
  
  # 6.1 Criar Usuário e Cliente
  user = User.create!(
    email: email, password: "password123", 
    role: :customer, verified: true
  )
  
  customer = Customer.create!(
    user: user, name: full_name, email: email,
    cpf: cpf[i],
    phone: "(11) 9#{rand(7..9)}#{rand(1000..9999)}-#{rand(1000..9999)}",
    active: true, 
    zip_code: cep[i], street: "Rua Exemplo", number: "#{100 + i}", neighborhood: "Bairro exemplo",
    city: "Cidade Exemplo", state: "UF"
  )

  # 6.2 Criar 1 Pet para cada cliente
  pet = Pet.create!(
    customer: customer, name: "Pet de #{names[i]}",
    species: ["Cão", "Gato"].sample, breed: "SRD",
    birth_date: (1..5).to_a.sample.years.ago, weight: rand(3.0..30.0), gender: [:male, :female].sample
  )

  # 6.3 Criar 5 Agendamentos Aleatórios em meses anteriores
  5.times do |j|
    service = Service.all.sample
    # Data aleatória entre 1 e 5 meses atrás
    past_date = rand(1..5).months.ago.beginning_of_month + rand(1..25).days + rand(8..18).hours
    
    app = Appointment.new(
      customer: customer, pet: pet, service: service,
      employee: [vet, groomer, admin].sample,
      starts_at: past_date,
      status: :completed,
      total_price: service.price
    )
    # Ignoramos validação de overlap apenas para o seed histórico não travar
    app.save!(validate: false)
  end

  # 6.4 Criar 5 Vendas Aleatórias em meses anteriores
  5.times do |k|
    product = Product.all.sample
    # Data aleatória entre 1 e 5 meses atrás
    past_date = rand(1..5).months.ago.beginning_of_month + rand(1..25).days
    
    # Criar a Venda usando 'new' para popular itens antes do save definitivo
    sale = Sale.new(
      user: admin,
      customer: customer,
      status: :paid,
      created_at: past_date,
      appointment: nil # Garantindo explicitamente que é uma venda de balcão
    )
    
    # Salva sem validações primeiro para gerar o ID para os SaleItems
    sale.save!(validate: false)

    # Adicionar Item à Venda
    sale.sale_items.create!(
      itemable: product,
      quantity: rand(1..3),
      unit_price: product.price,
      created_at: past_date
    )

    # Recalcula o total baseado nos itens inseridos e salva com validações
    sale.calculate_total
    sale.save! 

    # Registrar Movimentação de Estoque Auditável
    StockMovement.create!(
      product: product,
      user: admin,
      quantity: -(sale.sale_items.first.quantity),
      movement_type: :sale,
      note: "Venda Seed ##{sale.id}",
      created_at: past_date
    )

    # Registrar Transação Financeira (Certifique-se que o user_id é obrigatório na migration)
    FinancialTransaction.create!(
      sale: sale,
      user: admin,
      transaction_type: :income,
      payment_method: [:pix, :credit_card, :cash].sample,
      amount: sale.total_amount,
      description: "Venda Seed - #{product.name}",
      paid_at: past_date,
      created_at: past_date
    )
  end
end

# =========================================================
# FINALIZAÇÃO
# =========================================================
puts "\n--- Seed Finalizado com Sucesso! ---"
puts "Total de Usuários: #{User.count}"
puts "Total de Clientes: #{Customer.count}"
puts "Total de Vendas: #{Sale.count}"
puts "Total de Agendamentos: #{Appointment.count}"
puts "Total de Transações Financeiras: #{FinancialTransaction.count}"
puts "\nLogin Admin: admin@nomadeanimal.com / password123"

