require 'rails_helper'

RSpec.describe 'Product Browsing', type: :system do
  before do
    driven_by(:selenium_chrome_headless)
  end

  let!(:electronics) { create(:category, name: 'Electronics', description: 'Electronic devices') }
  let!(:books) { create(:category, name: 'Books', description: 'Reading materials') }
  let!(:laptop) do
    create(:product, :published, :in_stock, name: 'Gaming Laptop', price: 1299.99, category: electronics)
  end
  let!(:headphones) do
    create(:product, :published, :out_of_stock, name: 'Wireless Headphones', price: 199.99, category: electronics)
  end
  let!(:novel) { create(:product, :published, :in_stock, name: 'Mystery Novel', price: 14.99, category: books) }

  scenario 'Customer browses products by category' do
    # Visit homepage
    visit root_path
    expect(page).to have_content('Electronics')
    expect(page).to have_content('Books')

    # Click on Electronics category
    click_link 'Electronics'

    # Should see electronics products only
    expect(page).to have_content('Gaming Laptop')
    expect(page).to have_content('Wireless Headphones')
    expect(page).not_to have_content('Mystery Novel')

    # Should see category info
    expect(page).to have_content('Electronics')
    expect(page).to have_content('Electronic devices')

    # Click on a product
    click_link 'Gaming Laptop'

    # Should see product details
    expect(page).to have_content('Gaming Laptop')
    expect(page).to have_content('1299.99')
    expect(page).to have_content('Electronics')
    expect(page).to have_button('Add to Cart')
  end

  scenario 'Customer views out-of-stock product' do
    visit root_path
    click_link 'Electronics'
    click_link 'Wireless Headphones'

    expect(page).to have_content('Out of Stock')
    expect(page).to have_button('Add to Cart', disabled: true)
  end

  scenario 'Customer views all products' do
    visit root_path
    click_link 'All Products'

    expect(page).to have_content('Gaming Laptop')
    expect(page).to have_content('Wireless Headphones')
    expect(page).to have_content('Mystery Novel')
  end

  scenario 'Customer navigates using breadcrumbs' do
    visit category_path(electronics.slug)
    click_link laptop.name

    expect(page).to have_link('Home')
    expect(page).to have_link('Electronics')
  end
end
