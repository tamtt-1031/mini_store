FactoryBot.define do
  factory :order do
    sequence(:order_number) { |n| "ORD-#{Time.current.strftime('%Y%m%d')}-#{n.to_s.rjust(5, '0')}" }
    customer_name { Faker::Name.name }
    customer_email { Faker::Internet.email }
    customer_phone { Faker::PhoneNumber.phone_number }
    shipping_address { "#{Faker::Address.street_address}, #{Faker::Address.city}, #{Faker::Address.state_abbr} #{Faker::Address.zip_code}" }
    total_amount { 0.0 }
    payment_status { 'pending' }
    order_status { 'pending' }

    trait :paid do
      payment_status { 'paid' }
    end

    trait :failed_payment do
      payment_status { 'failed' }
    end

    trait :refunded do
      payment_status { 'refunded' }
    end

    trait :processing do
      order_status { 'processing' }
    end

    trait :shipped do
      order_status { 'shipped' }
    end

    trait :delivered do
      order_status { 'delivered' }
    end

    trait :cancelled do
      order_status { 'cancelled' }
    end

    trait :with_items do
      after(:create) do |order|
        create_list(:order_item, 3, order: order)
        order.update(total_amount: order.calculate_total)
      end
    end
  end
end
