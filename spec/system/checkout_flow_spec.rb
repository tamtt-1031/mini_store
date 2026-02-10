require 'rails_helper'

RSpec.describe 'Checkout Flow', type: :system do
  before do
    driven_by(:selenium_chrome_headless)
  end

  let!(:category) { create(:category) }
  let!(:product1) do
    create(:product, :published, :in_stock, name: 'Test Product 1', price: 29.99, stock_quantity: 10,
                                            category: category)
  end
  let!(:product2) do
    create(:product, :published, :in_stock, name: 'Test Product 2', price: 49.99, stock_quantity: 5, category: category)
  end

  scenario 'Customer completes full checkout flow' do
    # Add products to cart
    visit product_path(product1)
    click_button 'Add to Cart'

    visit product_path(product2)
    click_button 'Add to Cart'

    # View cart
    visit cart_path
    expect(page).to have_content('Test Product 1')
    expect(page).to have_content('Test Product 2')

    # Proceed to checkout
    click_link 'Proceed to Checkout'

    expect(page).to have_content('Checkout')
    expect(page).to have_content('Shipping Information')

    # Fill in customer information
    fill_in 'Full Name', with: 'John Doe'
    fill_in 'Email Address', with: 'john@example.com'
    fill_in 'Phone Number', with: '555-1234'
    fill_in 'Shipping Address', with: "123 Main St\nCity, State 12345"

    # Place order
    click_button 'Place Order'

    # Should see confirmation page
    expect(page).to have_content('Order Confirmed!')
    expect(page).to have_content('ORD-')
    expect(page).to have_content('John Doe')
    expect(page).to have_content('john@example.com')
    expect(page).to have_content('Test Product 1')
    expect(page).to have_content('Test Product 2')

    # Verify order was created
    order = Order.last
    expect(order.customer_name).to eq('John Doe')
    expect(order.customer_email).to eq('john@example.com')
    expect(order.order_items.count).to eq(2)
    expect(order.payment_status).to eq('paid')

    # Verify stock was decremented
    expect(product1.reload.stock_quantity).to eq(9)
    expect(product2.reload.stock_quantity).to eq(4)
  end

  scenario 'Customer cannot checkout with empty cart' do
    visit new_order_path

    expect(page).to have_content('empty')
    expect(current_path).to eq(cart_path)
  end

  scenario 'Checkout fails with invalid customer information' do
    visit product_path(product1)
    click_button 'Add to Cart'

    visit new_order_path

    # Submit with missing information
    fill_in 'Full Name', with: 'John Doe'
    # Leave email and other fields blank
    click_button 'Place Order'

    expect(page).to have_content('error')
    expect(page).to have_current_path(orders_path)
  end

  scenario 'Checkout fails when product goes out of stock' do
    # Add product to cart
    visit product_path(product1)
    click_button 'Add to Cart'

    # Simulate another user buying all remaining stock
    product1.update(stock_quantity: 0)

    visit new_order_path

    fill_in 'Full Name', with: 'John Doe'
    fill_in 'Email Address', with: 'john@example.com'
    fill_in 'Phone Number', with: '555-1234'
    fill_in 'Shipping Address', with: '123 Main St'

    click_button 'Place Order'

    expect(page).to have_content('stock')
    expect(Order.count).to eq(0)
  end

  scenario 'Cart is cleared after successful order' do
    visit product_path(product1)
    click_button 'Add to Cart'

    expect(page).to have_content('1') # Cart count

    visit new_order_path

    fill_in 'Full Name', with: 'John Doe'
    fill_in 'Email Address', with: 'john@example.com'
    fill_in 'Phone Number', with: '555-1234'
    fill_in 'Shipping Address', with: '123 Main St'

    click_button 'Place Order'

    expect(page).to have_content('Order Confirmed!')

    # Visit cart to verify it's empty
    visit cart_path
    expect(page).to have_content('empty')
  end

  scenario 'Customer can print order confirmation' do
    visit product_path(product1)
    click_button 'Add to Cart'

    visit new_order_path

    fill_in 'Full Name', with: 'John Doe'
    fill_in 'Email Address', with: 'john@example.com'
    fill_in 'Phone Number', with: '555-1234'
    fill_in 'Shipping Address', with: '123 Main St'

    click_button 'Place Order'

    expect(page).to have_button('Print Receipt')
  end
end
