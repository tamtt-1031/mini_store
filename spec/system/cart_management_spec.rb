require 'rails_helper'

RSpec.describe 'Cart Management', type: :system do
  before do
    driven_by(:selenium_chrome_headless)
  end

  let!(:product1) { create(:product, :published, :in_stock, name: 'Product 1', price: 29.99, stock_quantity: 10) }
  let!(:product2) { create(:product, :published, :in_stock, name: 'Product 2', price: 49.99, stock_quantity: 5) }
  let!(:out_of_stock_product) { create(:product, :published, :out_of_stock, name: 'Out of Stock Product') }

  scenario 'Customer adds product to cart from product page' do
    visit product_path(product1)

    expect(page).to have_button('Add to Cart')
    click_button 'Add to Cart'

    expect(page).to have_content('added to cart')
    expect(page).to have_content('1') # Cart count badge
  end

  scenario 'Customer views cart with items' do
    visit product_path(product1)
    click_button 'Add to Cart'

    visit product_path(product2)
    click_button 'Add to Cart'

    begin
      click_link 'Shopping Cart'
    rescue StandardError
      click_on('2')
    end

    expect(page).to have_content('Product 1')
    expect(page).to have_content('Product 2')
    expect(page).to have_content('29.99')
    expect(page).to have_content('49.99')
  end

  scenario 'Customer updates item quantity in cart' do
    visit product_path(product1)
    click_button 'Add to Cart'

    visit cart_path

    # Increment quantity
    within('tr', text: 'Product 1') do
      find('button', text: '+').click
    end

    expect(page).to have_content('Cart updated')
  end

  scenario 'Customer removes item from cart' do
    visit product_path(product1)
    click_button 'Add to Cart'

    visit cart_path

    accept_confirm do
      find('button[data-confirm]').click
    end

    expect(page).to have_content('removed')
    expect(page).to have_content('empty')
  end

  scenario 'Customer views empty cart' do
    visit cart_path

    expect(page).to have_content('empty')
    expect(page).to have_link('Continue Shopping')
  end

  scenario 'Customer clears cart' do
    visit product_path(product1)
    click_button 'Add to Cart'

    visit product_path(product2)
    click_button 'Add to Cart'

    visit cart_path

    accept_confirm do
      click_button 'Clear Cart'
    end

    expect(page).to have_content('cleared')
  end

  scenario 'Cannot add out of stock product to cart' do
    visit product_path(out_of_stock_product)

    expect(page).to have_button('Add to Cart', disabled: true)
  end
end
