require 'rails_helper'

RSpec.describe OrderItem, type: :model do
  # Associations
  describe 'associations' do
    it { should belong_to(:order) }
    it { should belong_to(:product) }
  end

  # Validations
  describe 'validations' do
    it { should validate_presence_of(:product_name) }
    it { should validate_presence_of(:quantity) }
    it { should validate_numericality_of(:quantity).only_integer.is_greater_than(0) }
    it { should validate_presence_of(:unit_price) }
    it { should validate_numericality_of(:unit_price).is_greater_than_or_equal_to(0) }
    it { should validate_presence_of(:subtotal) }
    it { should validate_numericality_of(:subtotal).is_greater_than_or_equal_to(0) }
  end

  # Callbacks
  describe 'callbacks' do
    describe '#snapshot_product_details' do
      let(:product) { create(:product, name: 'Test Product', price: 99.99) }
      let(:order) { create(:order) }

      it 'snapshots product name on create' do
        order_item = OrderItem.create(order: order, product: product, quantity: 1)
        expect(order_item.product_name).to eq('Test Product')
      end

      it 'snapshots product price on create' do
        order_item = OrderItem.create(order: order, product: product, quantity: 1)
        expect(order_item.unit_price).to eq(99.99)
      end

      it 'does not override manually set product_name' do
        order_item = OrderItem.create(order: order, product: product, quantity: 1, product_name: 'Custom Name')
        expect(order_item.product_name).to eq('Custom Name')
      end

      it 'does not override manually set unit_price' do
        order_item = OrderItem.create(order: order, product: product, quantity: 1, unit_price: 50.00)
        expect(order_item.unit_price).to eq(50.00)
      end

      it 'preserves snapshot when product changes' do
        order_item = OrderItem.create(order: order, product: product, quantity: 1)
        original_name = order_item.product_name
        original_price = order_item.unit_price

        product.update(name: 'New Name', price: 150.00)
        order_item.reload

        expect(order_item.product_name).to eq(original_name)
        expect(order_item.unit_price).to eq(original_price)
      end
    end

    describe '#calculate_subtotal' do
      let(:product) { create(:product, price: 25.00) }
      let(:order) { create(:order) }

      it 'calculates subtotal on create' do
        order_item = OrderItem.create(order: order, product: product, quantity: 3)
        expect(order_item.subtotal).to eq(75.00)
      end

      it 'recalculates subtotal when quantity changes' do
        order_item = create(:order_item, order: order, product: product, quantity: 2, unit_price: 25.00)
        order_item.update(quantity: 5)
        expect(order_item.subtotal).to eq(125.00)
      end

      it 'recalculates subtotal when unit_price changes' do
        order_item = create(:order_item, order: order, product: product, quantity: 2, unit_price: 25.00)
        order_item.update(unit_price: 30.00)
        expect(order_item.subtotal).to eq(60.00)
      end

      it 'handles decimal quantities correctly' do
        order_item = OrderItem.create(order: order, product: product, quantity: 2, unit_price: 19.99)
        expect(order_item.subtotal).to eq(39.98)
      end
    end
  end

  # Snapshot behavior
  describe 'snapshot behavior' do
    let(:product) { create(:product, name: 'Original Product', price: 100.00) }
    let(:order) { create(:order) }

    it 'creates historical record of product at time of purchase' do
      order_item = create(:order_item, order: order, product: product, quantity: 1)

      # Product changes after purchase
      product.update(name: 'Updated Product', price: 200.00)

      # Order item retains original data
      order_item.reload
      expect(order_item.product_name).to eq('Original Product')
      expect(order_item.unit_price).to eq(100.00)
    end

    it 'allows order reconstruction even if product deleted' do
      order_item = create(:order_item, order: order, product: product, quantity: 2)
      product_name = order_item.product_name
      unit_price = order_item.unit_price

      product.destroy

      order_item.reload
      expect(order_item.product_name).to eq(product_name)
      expect(order_item.unit_price).to eq(unit_price)
      expect(order_item.subtotal).to eq(unit_price * 2)
    end
  end

  # Edge cases
  describe 'edge cases' do
    let(:product) { create(:product) }
    let(:order) { create(:order) }

    it 'rejects zero quantity' do
      order_item = build(:order_item, order: order, product: product, quantity: 0)
      expect(order_item).not_to be_valid
      expect(order_item.errors[:quantity]).to be_present
    end

    it 'rejects negative quantity' do
      order_item = build(:order_item, order: order, product: product, quantity: -1)
      expect(order_item).not_to be_valid
      expect(order_item.errors[:quantity]).to be_present
    end

    it 'rejects negative unit_price' do
      order_item = build(:order_item, order: order, product: product, unit_price: -10.00)
      expect(order_item).not_to be_valid
      expect(order_item.errors[:unit_price]).to be_present
    end

    it 'accepts zero unit_price for free items' do
      order_item = build(:order_item, order: order, product: product, quantity: 1, unit_price: 0.00)
      expect(order_item).to be_valid
    end

    it 'handles large quantities' do
      order_item = build(:order_item, order: order, product: product, quantity: 10_000, unit_price: 1.00)
      expect(order_item).to be_valid
      expect(order_item.subtotal).to eq(10_000.00)
    end

    it 'handles high precision decimals' do
      order_item = build(:order_item, order: order, product: product, quantity: 3, unit_price: 33.33)
      expect(order_item).to be_valid
      expect(order_item.subtotal).to eq(99.99)
    end
  end
end
