require 'rails_helper'

RSpec.describe 'Products', type: :request do
  describe 'GET /products' do
    let!(:category) { create(:category) }
    let!(:published_products) { create_list(:product, 5, :published, category: category) }
    let!(:unpublished_products) { create_list(:product, 2, :unpublished, category: category) }

    it 'returns http success' do
      get products_path
      expect(response).to have_http_status(:success)
    end

    it 'shows only published products' do
      get products_path
      published_products.each do |product|
        expect(response.body).to include(product.name)
      end

      unpublished_products.each do |product|
        expect(response.body).not_to include(product.name)
      end
    end

    it 'displays product information' do
      get products_path
      product = published_products.first
      expect(response.body).to include(product.name)
      expect(response.body).to include(product.price.to_s)
      expect(response.body).to include(product.category.name)
    end

    it 'paginates results' do
      create_list(:product, 30, :published, category: category)
      get products_path
      # Check that pagination nav is present
      expect(response.body).to match(/page|pagination|next|prev/i)
    end
  end

  describe 'GET /products/:id' do
    let(:category) { create(:category) }
    let(:published_product) { create(:product, :published, category: category) }
    let(:unpublished_product) { create(:product, :unpublished, category: category) }
    let(:out_of_stock_product) { create(:product, :published, :out_of_stock, category: category) }

    it 'returns http success for published product' do
      get product_path(published_product)
      expect(response).to have_http_status(:success)
    end

    it 'shows product details' do
      get product_path(published_product)
      expect(response.body).to include(published_product.name)
      expect(response.body).to include(published_product.description)
      expect(response.body).to include(published_product.price.to_s)
      expect(response.body).to include(published_product.category.name)
    end

    it 'returns 404 for unpublished product' do
      expect do
        get product_path(unpublished_product)
      end.to raise_error(ActiveRecord::RecordNotFound)
    end

    it 'shows out-of-stock indicator' do
      get product_path(out_of_stock_product)
      expect(response.body).to include('Out of Stock').or include('out-of-stock')
    end

    it 'returns 404 for non-existent product' do
      expect do
        get product_path(id: 99_999)
      end.to raise_error(ActiveRecord::RecordNotFound)
    end
  end
end
