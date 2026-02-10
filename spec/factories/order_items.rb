FactoryBot.define do
  factory :order_item do
    association :order
    association :product
    quantity { 1 }

    # product_name, unit_price, and subtotal will be set by callbacks
    # but can be overridden if needed

    trait :multiple_quantity do
      quantity { rand(2..10) }
    end

    trait :custom_price do
      unit_price { 25.00 }
      product_name { 'Custom Item' }
    end
  end
end
