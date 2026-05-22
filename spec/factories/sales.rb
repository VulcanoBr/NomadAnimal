FactoryBot.define do
  factory :sale do
    association :user
    association :customer
    status { :pending }
    total_amount { 0 }

    # Garante que toda venda tenha pelo menos um item (validação do model)
    after(:build) do |sale|
      if sale.sale_items.empty?
        sale.sale_items << build(:sale_item, sale: sale)
      end
    end

    trait :paid do
      status { :paid }
    end

    trait :cancelled do
      status { :cancelled }
    end
  end

  factory :sale_item do
    association :sale
    association :itemable, factory: :product
    quantity { 1 }
    unit_price { 10.0 }
  end
end

