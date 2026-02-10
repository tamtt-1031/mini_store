FactoryBot.define do
  factory :category do
    sequence(:name) { |n| "Category #{n}" }
    description { Faker::Lorem.paragraph(sentence_count: 3) }

    trait :with_products do
      after(:create) do |category|
        create_list(:product, 5, category: category)
      end
    end
  end
end
