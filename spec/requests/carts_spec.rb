require 'rails_helper'

RSpec.describe 'Carts', type: :request do
  let(:product) { create(:product, :published, :in_stock, stock_quantity: 10, price: 99.99) }

  describe 'GET /cart' do
    it 'returns http success' do
      get cart_path
      expect(response).to have_http_status(:success)
    end

    it 'displays cart items' do
      # Add item to cart via session
      post add_item_cart_path, params: { product_id: product.id, quantity: 2 }

      get cart_path
      expect(response.body).to include(product.name)
      expect(response.body).to include('2')
    end

    it 'displays empty cart message when cart is empty' do
      get cart_path
      expect(response.body).to match(/empty|no items/i)
    end
  end

  describe 'POST /cart/add_item' do
    it 'adds product to cart' do
      post add_item_cart_path, params: { product_id: product.id, quantity: 2 }

      expect(response).to have_http_status(:found)
      expect(session[:cart][product.id.to_s]).to eq(2)
      expect(flash[:notice]).to include('added to cart')
    end

    it 'increments existing item quantity' do
      post add_item_cart_path, params: { product_id: product.id, quantity: 1 }
      post add_item_cart_path, params: { product_id: product.id, quantity: 2 }

      expect(session[:cart][product.id.to_s]).to eq(3)
    end

    it 'rejects out of stock products' do
      out_of_stock = create(:product, :published, :out_of_stock)
      post add_item_cart_path, params: { product_id: out_of_stock.id, quantity: 1 }

      expect(flash[:alert]).to include('out of stock')
    end

    it 'validates stock quantity' do
      post add_item_cart_path, params: { product_id: product.id, quantity: 15 }

      expect(flash[:alert]).to include('stock')
    end
  end

  describe 'PATCH /cart/update_item' do
    before do
      post add_item_cart_path, params: { product_id: product.id, quantity: 5 }
    end

    it 'updates item quantity' do
      patch update_item_cart_path, params: { product_id: product.id, quantity: 3 }

      expect(session[:cart][product.id.to_s]).to eq(3)
      expect(flash[:notice]).to be_present
    end

    it 'removes item when quantity is zero' do
      patch update_item_cart_path, params: { product_id: product.id, quantity: 0 }

      expect(session[:cart][product.id.to_s]).to be_nil
    end
  end

  describe 'DELETE /cart/remove_item' do
    before do
      post add_item_cart_path, params: { product_id: product.id, quantity: 2 }
    end

    it 'removes item from cart' do
      delete remove_item_cart_path, params: { product_id: product.id }

      expect(session[:cart][product.id.to_s]).to be_nil
      expect(flash[:notice]).to include('removed')
    end
  end

  describe 'DELETE /cart (clear cart)' do
    before do
      post add_item_cart_path, params: { product_id: product.id, quantity: 2 }
    end

    it 'clears all items from cart' do
      delete cart_path

      expect(session[:cart]).to be_empty
      expect(flash[:notice]).to include('cleared')
    end
  end
end
