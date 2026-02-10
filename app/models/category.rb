class Category < ApplicationRecord
  # Associations
  has_many :products, dependent: :restrict_with_error

  # Validations
  validates :name, presence: true, length: { maximum: 255 }
  validates :slug, presence: true, uniqueness: true

  # Callbacks
  before_validation :generate_slug

  private

  def generate_slug
    self.slug = name.parameterize if name.present?
  end
end
