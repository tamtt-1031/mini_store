require 'rails_helper'

RSpec.describe Cart::AddItemService do
  describe '#call' do
    let(:product) { create(:product, :published, :in_stock, stock_quantity: 10) }
    let(:cart) { {} }
    let(:service) { described_class.new(cart, product.id, 2) }

    context 'when product is available' do
      it 'adds new item to cart' do
        result = service.call

        expect(result[:success]).to be true
        expect(cart[product.id.to_s]).to eq(2)
      end

      it 'increments existing item quantity' do
        cart[product.id.to_s] = 3
        result = service.call

        expect(result[:success]).to be true
        expect(cart[product.id.to_s]).to eq(5)
      end
    end

    context 'when product is out of stock' do
      let(:product) { create(:product, :published, :out_of_stock) }

      it 'returns error' do
        result = service.call

        expect(result[:success]).to be false
        expect(result[:error]).to include('out of stock')
      end
    end

    context 'when requested quantity exceeds stock' do
      it 'returns error' do
        service = described_class.new(cart, product.id, 15)
        result = service.call

        expect(result[:success]).to be false
        expect(result[:error]).to include('stock')
      end
    end

    context 'when product does not exist' do
      it 'returns error' do
        service = described_class.new(cart, 99_999, 1)
        result = service.call

        expect(result[:success]).to be false
        expect(result[:error]).to be_present
      end
    end

    context 'when product is unpublished' do
      let(:product) { create(:product, :unpublished) }

      it 'returns error' do
        result = service.call

        expect(result[:success]).to be false
        expect(result[:error]).to include('available')
      end
    end
  end
end
