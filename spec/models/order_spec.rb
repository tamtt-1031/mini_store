require 'rails_helper'

RSpec.describe Order, type: :model do
  # Associations
  describe 'associations' do
    it { should have_many(:order_items).dependent(:destroy) }
  end

  # Validations
  describe 'validations' do
    it { should validate_presence_of(:order_number) }
    it { should validate_uniqueness_of(:order_number) }
    it { should validate_presence_of(:customer_name) }
    it { should validate_presence_of(:customer_email) }
    it { should validate_presence_of(:customer_phone) }
    it { should validate_presence_of(:shipping_address) }
    it { should validate_presence_of(:total_amount) }
    it { should validate_numericality_of(:total_amount).is_greater_than_or_equal_to(0) }
    it { should validate_presence_of(:payment_status) }
    it { should validate_presence_of(:order_status) }

    it 'validates email format' do
      order = build(:order, customer_email: 'invalid_email')
      expect(order).not_to be_valid
      expect(order.errors[:customer_email]).to be_present
    end

    it 'accepts valid email format' do
      order = build(:order, customer_email: 'test@example.com')
      order.valid?
      expect(order.errors[:customer_email]).to be_empty
    end
  end

  # Enums
  describe 'enums' do
    it 'defines payment_status enum' do
      should define_enum_for(:payment_status)
        .with_values(pending: 'pending', paid: 'paid', failed: 'failed', refunded: 'refunded')
        .with_prefix(:payment_status)
    end

    it 'defines order_status enum' do
      should define_enum_for(:order_status)
        .with_values(pending: 'pending', processing: 'processing', shipped: 'shipped', delivered: 'delivered', cancelled: 'cancelled')
        .with_prefix(:order_status)
    end
  end

  # Callbacks
  describe 'callbacks' do
    describe '#generate_order_number' do
      it 'generates order_number before creation' do
        order = build(:order, order_number: nil)
        order.save
        expect(order.order_number).to be_present
      end

      it 'generates order_number with correct format' do
        order = create(:order, order_number: nil)
        expect(order.order_number).to match(/\AORD-\d{8}-\d{5}\z/)
      end

      it 'generates unique order_numbers for same day' do
        order1 = create(:order, order_number: nil)
        order2 = create(:order, order_number: nil)
        expect(order1.order_number).not_to eq(order2.order_number)
      end

      it 'uses current date in order_number' do
        Timecop.freeze(Time.zone.local(2024, 5, 15)) do
          order = create(:order, order_number: nil)
          expect(order.order_number).to start_with('ORD-20240515-')
        end
      end

      it 'increments sequence for same day orders' do
        Timecop.freeze(Time.zone.local(2024, 5, 15)) do
          order1 = create(:order, order_number: nil)
          order2 = create(:order, order_number: nil)
          expect(order1.order_number).to eq('ORD-20240515-00001')
          expect(order2.order_number).to eq('ORD-20240515-00002')
        end
      end

      it 'does not override existing order_number' do
        order = build(:order, order_number: 'CUSTOM-123')
        order.save
        expect(order.order_number).to eq('CUSTOM-123')
      end
    end
  end

  # Methods
  describe '#calculate_total' do
    it 'returns 0 for order with no items' do
      order = create(:order)
      expect(order.calculate_total).to eq(0)
    end

    it 'calculates total from all order items' do
      order = create(:order)
      create(:order_item, order: order, quantity: 2, unit_price: 10.00)
      create(:order_item, order: order, quantity: 1, unit_price: 15.50)
      expect(order.calculate_total).to eq(35.50)
    end
  end

  # Status transitions
  describe 'status transitions' do
    let(:order) { create(:order) }

    describe 'payment_status transitions' do
      it 'starts with pending payment status' do
        expect(order.payment_status_pending?).to be true
      end

      it 'can transition to paid' do
        order.payment_status_paid!
        expect(order.payment_status_paid?).to be true
      end

      it 'can transition to failed' do
        order.payment_status_failed!
        expect(order.payment_status_failed?).to be true
      end

      it 'can transition to refunded' do
        order.payment_status_refunded!
        expect(order.payment_status_refunded?).to be true
      end
    end

    describe 'order_status transitions' do
      it 'starts with pending order status' do
        expect(order.order_status_pending?).to be true
      end

      it 'can transition to processing' do
        order.order_status_processing!
        expect(order.order_status_processing?).to be true
      end

      it 'can transition to shipped' do
        order.order_status_shipped!
        expect(order.order_status_shipped?).to be true
      end

      it 'can transition to delivered' do
        order.order_status_delivered!
        expect(order.order_status_delivered?).to be true
      end

      it 'can transition to cancelled' do
        order.order_status_cancelled!
        expect(order.order_status_cancelled?).to be true
      end
    end
  end

  # Edge cases
  describe 'edge cases' do
    it 'handles large total amounts' do
      order = build(:order, total_amount: 99_999_999.99)
      expect(order).to be_valid
    end

    it 'rejects negative total amounts' do
      order = build(:order, total_amount: -10.00)
      expect(order).not_to be_valid
      expect(order.errors[:total_amount]).to be_present
    end

    it 'handles special characters in shipping address' do
      order = build(:order, shipping_address: "123 Main St., Apt #5\nCity, State 12345")
      expect(order).to be_valid
    end
  end
end
