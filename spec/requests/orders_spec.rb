require 'rails_helper'

RSpec.describe 'Orders', type: :request do
  let(:category) { create(:category) }
  let(:product1) { create(:product, :published, :in_stock, price: 29.99, stock_quantity: 10, category: category) }
  let(:product2) { create(:product, :published, :in_stock, price: 49.99, stock_quantity: 5, category: category) }

  describe 'GET /orders/new' do
    context 'with items in cart' do
      before do
        post add_item_cart_path, params: { product_id: product1.id, quantity: 2 }
        post add_item_cart_path, params: { product_id: product2.id, quantity: 1 }
      end

      it 'returns http success' do
        get new_order_path
        expect(response).to have_http_status(:success)
      end

      it 'displays cart items for review' do
        get new_order_path
        expect(response.body).to include(product1.name)
        expect(response.body).to include(product2.name)
      end

      it 'displays order total' do
        get new_order_path
        total = (product1.price * 2) + (product2.price * 1)
        expect(response.body).to include(total.to_s)
      end
    end

    context 'with empty cart' do
      it 'redirects to cart page with alert' do
        get new_order_path
        expect(response).to redirect_to(cart_path)
        follow_redirect!
        expect(response.body).to match(/empty/i)
      end
    end
  end

  describe 'POST /orders' do
    let(:valid_attributes) do
      {
        customer_name: 'John Doe',
        customer_email: 'john@example.com',
        customer_phone: '555-1234',
        shipping_address: '123 Main St, City, State 12345'
      }
    end

    before do
      post add_item_cart_path, params: { product_id: product1.id, quantity: 2 }
      post add_item_cart_path, params: { product_id: product2.id, quantity: 1 }
    end

    context 'with valid data' do
      it 'creates a new order' do
        expect do
          post orders_path, params: { order: valid_attributes }
        end.to change(Order, :count).by(1)
      end

      it 'creates order items' do
        expect do
          post orders_path, params: { order: valid_attributes }
        end.to change(OrderItem, :count).by(2)
      end

      it 'decrements product stock' do
        expect do
          post orders_path, params: { order: valid_attributes }
          product1.reload
          product2.reload
        end.to change { product1.stock_quantity }.by(-2)
                                                 .and change { product2.stock_quantity }.by(-1)
      end

      it 'clears the cart' do
        post orders_path, params: { order: valid_attributes }
        expect(session[:cart]).to be_empty
      end

      it 'redirects to confirmation page' do
        post orders_path, params: { order: valid_attributes }
        order = Order.last
        expect(response).to redirect_to(confirmation_order_path(order))
      end
    end

    context 'with invalid data' do
      it 're-renders the form with errors' do
        post orders_path, params: { order: { customer_name: '' } }
        expect(response).to have_http_status(:unprocessable_entity)
      end

      it 'does not create order with missing fields' do
        expect do
          post orders_path, params: { order: { customer_name: 'Test' } }
        end.not_to change(Order, :count)
      end
    end

    context 'when product goes out of stock during checkout' do
      it 'fails with appropriate error' do
        product1.update(stock_quantity: 1)

        post orders_path, params: { order: valid_attributes }
        expect(response).to have_http_status(:unprocessable_entity)
        expect(response.body).to match(/stock|available/i)
      end

      it 'does not create order or decrement stock' do
        product1.update(stock_quantity: 1)

        expect do
          post orders_path, params: { order: valid_attributes }
        end.not_to change(Order, :count)

        expect(product1.reload.stock_quantity).to eq(1)
      end
    end

    context 'with empty cart' do
      before { delete cart_path }

      it 'redirects to cart page' do
        post orders_path, params: { order: valid_attributes }
        expect(response).to redirect_to(cart_path)
      end
    end
  end

  describe 'GET /orders/:id/confirmation' do
    let(:order) { create(:order, :with_items) }

    it 'returns http success' do
      get confirmation_order_path(order)
      expect(response).to have_http_status(:success)
    end

    it 'displays order details' do
      get confirmation_order_path(order)
      expect(response.body).to include(order.order_number)
      expect(response.body).to include(order.customer_name)
    end
  end
end
