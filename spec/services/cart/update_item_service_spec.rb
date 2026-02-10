require 'rails_helper'

RSpec.describe Cart::UpdateItemService do
  describe '#call' do
    let(:product) { create(:product, :published, :in_stock, stock_quantity: 10) }
    let(:cart) { { product.id.to_s => 5 } }

    context 'with valid quantity' do
      it 'updates item quantity' do
        service = described_class.new(cart, product.id, 3)
        result = service.call

        expect(result[:success]).to be true
        expect(cart[product.id.to_s]).to eq(3)
      end
    end

    context 'with quantity exceeding stock' do
      it 'returns error' do
        service = described_class.new(cart, product.id, 15)
        result = service.call

        expect(result[:success]).to be false
        expect(result[:error]).to include('stock')
      end
    end

    context 'with zero or negative quantity' do
      it 'removes item from cart' do
        service = described_class.new(cart, product.id, 0)
        result = service.call

        expect(result[:success]).to be true
        expect(cart[product.id.to_s]).to be_nil
      end
    end

    context 'when item not in cart' do
      it 'returns error' do
        service = described_class.new(cart, 99_999, 1)
        result = service.call

        expect(result[:success]).to be false
        expect(result[:error]).to be_present
      end
    end
  end
end
