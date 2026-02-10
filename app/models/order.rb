class Order < ApplicationRecord
  # Associations
  has_many :order_items, dependent: :destroy

  # Enums
  enum payment_status: {
    pending: 'pending',
    paid: 'paid',
    failed: 'failed',
    refunded: 'refunded'
  }, _prefix: true

  enum order_status: {
    pending: 'pending',
    processing: 'processing',
    shipped: 'shipped',
    delivered: 'delivered',
    cancelled: 'cancelled'
  }, _prefix: true

  # Validations
  validates :order_number, presence: true, uniqueness: true
  validates :customer_name, presence: true
  validates :customer_email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :customer_phone, presence: true
  validates :shipping_address, presence: true
  validates :total_amount, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :payment_status, presence: true
  validates :order_status, presence: true

  # Callbacks
  before_validation :generate_order_number, on: :create

  # Methods
  def calculate_total
    order_items.sum(&:subtotal)
  end

  private

  def generate_order_number
    return if order_number.present?

    date_prefix = Time.current.strftime('%Y%m%d')
    sequence = Order.where('order_number LIKE ?', "ORD-#{date_prefix}-%").count + 1
    self.order_number = format('ORD-%s-%05d', date_prefix, sequence)
  end
end
