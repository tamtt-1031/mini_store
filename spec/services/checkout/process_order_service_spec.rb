require 'rails_helper'

RSpec.describe Checkout::ProcessOrderService do
  describe '#call' do
    let(:category) { create(:category) }
    let(:product1) { create(:product, :published, :in_stock, price: 29.99, stock_quantity: 10, category: category) }
    let(:product2) { create(:product, :published, :in_stock, price: 49.99, stock_quantity: 5, category: category) }
    let(:cart) { { product1.id.to_s => 2, product2.id.to_s => 1 } }
    let(:customer_params) do
      {
        customer_name: 'John Doe',
        customer_email: 'john@example.com',
        customer_phone: '555-1234',
        shipping_address: '123 Main St, City, State 12345'
      }
    end

    context 'with valid data' do
      it 'creates an order' do
        service = described_class.new(cart, customer_params)

        expect do
          service.call
        end.to change(Order, :count).by(1)
      end

      it 'creates order items with product snapshots' do
        service = described_class.new(cart, customer_params)

        expect do
          service.call
        end.to change(OrderItem, :count).by(2)

        order = Order.last
        item1 = order.order_items.find_by(product_id: product1.id)

        expect(item1.product_name).to eq(product1.name)
        expect(item1.unit_price).to eq(product1.price)
        expect(item1.quantity).to eq(2)
      end

      it 'decrements product stock' do
        service = described_class.new(cart, customer_params)

        expect do
          service.call
          product1.reload
          product2.reload
        end.to change { product1.stock_quantity }.by(-2)
                                                 .and change { product2.stock_quantity }.by(-1)
      end

      it 'calculates correct order total' do
        service = described_class.new(cart, customer_params)
        result = service.call

        order = result[:order]
        expected_total = (product1.price * 2) + (product2.price * 1)

        expect(order.total_amount).to eq(expected_total)
      end

      it 'returns success with order' do
        service = described_class.new(cart, customer_params)
        result = service.call

        expect(result[:success]).to be true
        expect(result[:order]).to be_a(Order)
        expect(result[:order].persisted?).to be true
      end
    end

    context 'when stock becomes insufficient during checkout' do
      it 'rolls back transaction' do
        # Simulate another user buying items concurrently
        product1.update(stock_quantity: 1)

        service = described_class.new(cart, customer_params)

        expect do
          service.call
        end.not_to change(Order, :count)

        expect(product1.reload.stock_quantity).to eq(1) # Not decremented
      end

      it 'returns error' do
        product1.update(stock_quantity: 1)

        service = described_class.new(cart, customer_params)
        result = service.call

        expect(result[:success]).to be false
        expect(result[:error]).to be_present
      end
    end

    context 'with pessimistic locking' do
      it 'locks products during transaction' do
        service = described_class.new(cart, customer_params)

        # This test ensures pessimistic locking is used
        # In real scenario, concurrent transactions would wait
        expect(Product).to receive(:lock).and_call_original

        service.call
      end
    end
  end
end
