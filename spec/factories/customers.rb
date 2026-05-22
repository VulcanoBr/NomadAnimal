FactoryBot.define do
  factory :customer do
    association :user, factory: [:user, :customer_user]
    name { Faker::Name.name }
    email { Faker::Internet.unique.email }
    phone { Faker::PhoneNumber.cell_phone }
    cpf { CPF.generate(true) }
    zip_code { Faker::Address.zip_code }
  end
end
