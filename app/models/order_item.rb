class OrderItem < ApplicationRecord
  # Associations
  belongs_to :order
  belongs_to :product

  # Validations
  validates :product_name, presence: true
  validates :quantity, presence: true, numericality: { only_integer: true, greater_than: 0 }
  validates :unit_price, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :subtotal, presence: true, numericality: { greater_than_or_equal_to: 0 }

  # Callbacks
  before_validation :snapshot_product_details, on: :create
  before_validation :calculate_subtotal

  private

  def snapshot_product_details
    return unless product

    self.product_name ||= product.name
    self.unit_price ||= product.price
  end

  def calculate_subtotal
    return unless quantity && unit_price

    self.subtotal = quantity * unit_price
  end
end
