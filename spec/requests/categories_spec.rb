require 'rails_helper'

RSpec.describe 'Categories', type: :request do
  describe 'GET /categories/:slug' do
    let!(:category) { create(:category, name: 'Electronics') }
    let!(:other_category) { create(:category, name: 'Books') }
    let!(:category_products) { create_list(:product, 10, :published, category: category) }
    let!(:other_products) { create_list(:product, 5, :published, category: other_category) }
    let!(:unpublished_in_category) { create_list(:product, 3, :unpublished, category: category) }

    it 'returns http success' do
      get category_path(category.slug)
      expect(response).to have_http_status(:success)
    end

    it 'shows category information' do
      get category_path(category.slug)
      expect(response.body).to include(category.name)
      expect(response.body).to include(category.description)
    end

    it 'shows only products from this category' do
      get category_path(category.slug)

      category_products.each do |product|
        expect(response.body).to include(product.name)
      end

      other_products.each do |product|
        expect(response.body).not_to include(product.name)
      end
    end

    it 'shows only published products' do
      get category_path(category.slug)

      unpublished_in_category.each do |product|
        expect(response.body).not_to include(product.name)
      end
    end

    it 'paginates results' do
      create_list(:product, 30, :published, category: category)
      get category_path(category.slug)
      expect(response.body).to match(/page|pagination|next|prev/i)
    end

    it 'returns 404 for non-existent category' do
      expect do
        get category_path('non-existent-slug')
      end.to raise_error(ActiveRecord::RecordNotFound)
    end
  end
end
