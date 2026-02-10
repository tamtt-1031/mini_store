require 'rails_helper'

RSpec.describe Checkout::ValidateService do
  describe '#call' do
    let(:product1) { create(:product, :published, :in_stock, stock_quantity: 10) }
    let(:product2) { create(:product, :published, :in_stock, stock_quantity: 5) }
    let(:cart) { { product1.id.to_s => 2, product2.id.to_s => 1 } }
    let(:valid_params) do
      {
        customer_name: 'John Doe',
        customer_email: 'john@example.com',
        customer_phone: '555-1234',
        shipping_address: '123 Main St'
      }
    end

    context 'with valid cart and params' do
      it 'returns success' do
        service = described_class.new(cart, valid_params)
        result = service.call

        expect(result[:success]).to be true
        expect(result[:errors]).to be_empty
      end
    end

    context 'with empty cart' do
      it 'returns error' do
        service = described_class.new({}, valid_params)
        result = service.call

        expect(result[:success]).to be false
        expect(result[:errors]).to include(/cart.*empty/i)
      end
    end

    context 'with insufficient stock' do
      it 'returns error' do
        cart_with_excess = { product1.id.to_s => 15 }
        service = described_class.new(cart_with_excess, valid_params)
        result = service.call

        expect(result[:success]).to be false
        expect(result[:errors]).to include(/stock/i)
      end
    end

    context 'with missing customer data' do
      it 'returns error for missing name' do
        params = valid_params.merge(customer_name: '')
        service = described_class.new(cart, params)
        result = service.call

        expect(result[:success]).to be false
        expect(result[:errors]).to include(/name/i)
      end

      it 'returns error for invalid email' do
        params = valid_params.merge(customer_email: 'invalid')
        service = described_class.new(cart, params)
        result = service.call

        expect(result[:success]).to be false
        expect(result[:errors]).to include(/email/i)
      end
    end
  end
end
