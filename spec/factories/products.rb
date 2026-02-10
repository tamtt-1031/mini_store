FactoryBot.define do
  factory :product do
    association :category
    sequence(:name) { |n| "Product #{n}" }
    description { Faker::Lorem.paragraph(sentence_count: 5) }
    price { Faker::Commerce.price(range: 10.0..1000.0) }
    stock_quantity { rand(1..100) }
    published { false }

    trait :published do
      published { true }
    end

    trait :unpublished do
      published { false }
    end

    trait :out_of_stock do
      stock_quantity { 0 }
    end

    trait :low_stock do
      stock_quantity { rand(1..9) }
    end

    trait :in_stock do
      stock_quantity { rand(10..100) }
    end
  end
end
