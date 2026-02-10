class Product < ApplicationRecord
  has_paper_trail

  # Associations
  belongs_to :category
  has_many :order_items, dependent: :restrict_with_error
  has_many_attached :images

  # Validations
  validates :name, presence: true, length: { maximum: 255 }
  validates :price, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :stock_quantity, presence: true, numericality: { greater_than_or_equal_to: 0, only_integer: true }

  # Scopes
  scope :published, -> { where(published: true) }
  scope :unpublished, -> { where(published: false) }
  scope :in_stock, -> { where('stock_quantity > ?', 0) }
  scope :out_of_stock, -> { where(stock_quantity: 0) }
  scope :low_stock, -> { where('stock_quantity < ?', 10).where('stock_quantity > ?', 0) }

  # Methods
  def in_stock?
    stock_quantity.positive?
  end

  def out_of_stock?
    stock_quantity.zero?
  end

  def low_stock?
    stock_quantity < 10 && stock_quantity.positive?
  end
end
