# frozen_string_literal: true

# Clear existing data
puts 'Cleaning database...'
OrderItem.destroy_all
Order.destroy_all
Product.destroy_all
Category.destroy_all
AdminUser.destroy_all

# Create Admin users
puts 'Creating admins...'
AdminUser.create!(
  email: 'admin@ministore.com',
  password: 'password123',
  password_confirmation: 'password123'
)

AdminUser.create!(
  email: 'manager@ministore.com',
  password: 'password123',
  password_confirmation: 'password123'
)

puts "Created #{AdminUser.count} admins"

# Create Categories
puts 'Creating categories...'
electronics = Category.create!(
  name: 'Electronics',
  description: 'Electronic devices and accessories'
)

clothing = Category.create!(
  name: 'Clothing',
  description: 'Fashion and apparel'
)

books = Category.create!(
  name: 'Books',
  description: 'Books and publications'
)

home = Category.create!(
  name: 'Home & Garden',
  description: 'Home improvement and garden supplies'
)

sports = Category.create!(
  name: 'Sports & Outdoors',
  description: 'Sports equipment and outdoor gear'
)

puts "Created #{Category.count} categories"

# Create Products
puts 'Creating products...'

# Electronics products
15.times do |i|
  Product.create!(
    category: electronics,
    name: "#{%w[Smartphone Laptop Tablet Headphones Camera].sample} #{i + 1}",
    description: Faker::Lorem.paragraph(sentence_count: 3),
    price: rand(99.99..1999.99).round(2),
    stock_quantity: rand(0..100),
    published: [true, true, true, false].sample # 75% published
  )
end

# Clothing products
20.times do |i|
  Product.create!(
    category: clothing,
    name: "#{%w[T-Shirt Jeans Dress Jacket Shoes].sample} #{i + 1}",
    description: Faker::Lorem.paragraph(sentence_count: 2),
    price: rand(19.99..299.99).round(2),
    stock_quantity: rand(0..150),
    published: [true, true, true, false].sample
  )
end

# Books products
12.times do |i|
  Product.create!(
    category: books,
    name: "#{%w[Fiction Non-Fiction Biography Mystery Science].sample} Book #{i + 1}",
    description: Faker::Lorem.paragraph(sentence_count: 4),
    price: rand(9.99..49.99).round(2),
    stock_quantity: rand(0..200),
    published: [true, true, true, false].sample
  )
end

# Home & Garden products
10.times do |i|
  Product.create!(
    category: home,
    name: "#{['Lamp', 'Chair', 'Table', 'Plant', 'Tool Set'].sample} #{i + 1}",
    description: Faker::Lorem.paragraph(sentence_count: 3),
    price: rand(29.99..599.99).round(2),
    stock_quantity: rand(0..80),
    published: [true, true, true, false].sample
  )
end

# Sports products
8.times do |i|
  Product.create!(
    category: sports,
    name: "#{['Basketball', 'Tennis Racket', 'Yoga Mat', 'Dumbbell Set', 'Bicycle'].sample} #{i + 1}",
    description: Faker::Lorem.paragraph(sentence_count: 2),
    price: rand(24.99..899.99).round(2),
    stock_quantity: rand(0..60),
    published: [true, true, true, false].sample
  )
end

puts "Created #{Product.count} products"
puts "  - Published: #{Product.published.count}"
puts "  - Unpublished: #{Product.unpublished.count}"
puts "  - In stock: #{Product.in_stock.count}"
puts "  - Out of stock: #{Product.out_of_stock.count}"

# Create sample orders
puts 'Creating orders...'

10.times do |_i|
  order = Order.create!(
    customer_name: Faker::Name.name,
    customer_email: Faker::Internet.email,
    customer_phone: Faker::PhoneNumber.phone_number,
    shipping_address: "#{Faker::Address.street_address}, #{Faker::Address.city}, #{Faker::Address.state_abbr} #{Faker::Address.zip_code}",
    total_amount: 0,
    payment_status: %w[pending paid paid paid].sample, # 75% paid
    order_status: %w[pending processing shipped delivered].sample
  )

  # Add 1-5 items to each order
  rand(1..5).times do
    product = Product.published.sample
    next unless product

    OrderItem.create!(
      order: order,
      product: product,
      quantity: rand(1..3)
    )
  end

  # Update order total
  order.update!(total_amount: order.calculate_total)
end

puts "Created #{Order.count} orders"
puts "  - Total order items: #{OrderItem.count}"

puts "\n✅ Seeds completed successfully!"
puts "\nAdmin credentials:"
puts '  Email: admin@ministore.com'
puts '  Password: password123'
puts "\n  Email: manager@ministore.com"
puts '  Password: password123'
