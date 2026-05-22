FactoryBot.define do
  factory :product do
    association :category
    name { Faker::Commerce.product_name }
    price { Faker::Commerce.price(range: 10.0..100.0) }
    stock_quantity { 10 }
    active { true }
    description { Faker::Lorem.sentence }
    sku { Faker::Code.unique.ean }

    trait :out_of_stock do
      stock_quantity { 0 }
    end

    trait :inactive do
      active { false }
    end
  end
end

FactoryBot.define do
  factory :category do
    name { Faker::Commerce.department }
    active { true }
  end
end
