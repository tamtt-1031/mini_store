require 'rails_helper'

RSpec.describe Cart::RemoveItemService do
  describe '#call' do
    let(:product) { create(:product, :published) }
    let(:cart) { { product.id.to_s => 3 } }

    it 'removes item from cart' do
      service = described_class.new(cart, product.id)
      result = service.call

      expect(result[:success]).to be true
      expect(cart[product.id.to_s]).to be_nil
    end

    it 'handles non-existent items gracefully' do
      service = described_class.new(cart, 99_999)
      result = service.call

      expect(result[:success]).to be true
    end
  end
end
