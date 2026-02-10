require 'rails_helper'

RSpec.describe Product, type: :model do
  describe 'associations' do
    it { should belong_to(:category) }
  end

  describe 'validations' do
    it { should validate_presence_of(:name) }
    it { should validate_presence_of(:price) }
    it { should validate_presence_of(:stock_quantity) }
    it { should validate_length_of(:name).is_at_most(255) }
    it { should validate_numericality_of(:price).is_greater_than_or_equal_to(0) }
    it { should validate_numericality_of(:stock_quantity).is_greater_than_or_equal_to(0).only_integer }
  end

  describe 'scopes' do
    let!(:published_product) { create(:product, :published) }
    let!(:unpublished_product) { create(:product, :unpublished) }
    let!(:in_stock_product) { create(:product, stock_quantity: 10) }
    let!(:out_of_stock_product) { create(:product, :out_of_stock) }
    let!(:low_stock_product) { create(:product, stock_quantity: 5) }

    it 'returns only published products' do
      expect(Product.published).to include(published_product)
      expect(Product.published).not_to include(unpublished_product)
    end

    it 'returns only unpublished products' do
      expect(Product.unpublished).to include(unpublished_product)
      expect(Product.unpublished).not_to include(published_product)
    end

    it 'returns only in-stock products' do
      expect(Product.in_stock).to include(in_stock_product)
      expect(Product.in_stock).not_to include(out_of_stock_product)
    end

    it 'returns only out-of-stock products' do
      expect(Product.out_of_stock).to include(out_of_stock_product)
      expect(Product.out_of_stock).not_to include(in_stock_product)
    end

    it 'returns only low-stock products' do
      expect(Product.low_stock).to include(low_stock_product)
      expect(Product.low_stock).not_to include(out_of_stock_product)
      expect(Product.low_stock).not_to include(in_stock_product)
    end
  end

  describe '#in_stock?' do
    it 'returns true when stock_quantity > 0' do
      product = build(:product, stock_quantity: 5)
      expect(product.in_stock?).to be true
    end

    it 'returns false when stock_quantity is 0' do
      product = build(:product, stock_quantity: 0)
      expect(product.in_stock?).to be false
    end
  end

  describe '#out_of_stock?' do
    it 'returns true when stock_quantity is 0' do
      product = build(:product, stock_quantity: 0)
      expect(product.out_of_stock?).to be true
    end

    it 'returns false when stock_quantity > 0' do
      product = build(:product, stock_quantity: 5)
      expect(product.out_of_stock?).to be false
    end
  end

  describe '#low_stock?' do
    it 'returns true when stock_quantity < 10 and > 0' do
      product = build(:product, stock_quantity: 5)
      expect(product.low_stock?).to be true
    end

    it 'returns false when stock_quantity >= 10' do
      product = build(:product, stock_quantity: 10)
      expect(product.low_stock?).to be false
    end

    it 'returns false when stock_quantity is 0' do
      product = build(:product, stock_quantity: 0)
      expect(product.low_stock?).to be false
    end
  end

  describe 'edge cases' do
    it 'rejects negative price' do
      product = build(:product, price: -10)
      expect(product).not_to be_valid
      expect(product.errors[:price]).to be_present
    end

    it 'rejects negative stock' do
      product = build(:product, stock_quantity: -5)
      expect(product).not_to be_valid
      expect(product.errors[:stock_quantity]).to be_present
    end

    it 'accepts zero price' do
      product = build(:product, price: 0)
      expect(product).to be_valid
    end

    it 'accepts zero stock' do
      product = build(:product, stock_quantity: 0)
      expect(product).to be_valid
    end
  end
end
