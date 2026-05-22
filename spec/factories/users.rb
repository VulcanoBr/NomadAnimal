FactoryBot.define do
  factory :user do
    email { Faker::Internet.unique.email }
    password { "password123" }
    role { :employee }

    trait :admin do
      role { :admin }
    end

    trait :employee do
      role { :employee }
    end

    trait :customer_user do
      role { :customer }
    end
  end
end
