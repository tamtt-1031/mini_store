require 'rails_helper'

RSpec.describe Category, type: :model do
  describe 'associations' do
    it { should have_many(:products).dependent(:restrict_with_error) }
  end

  describe 'validations' do
    it { should validate_presence_of(:name) }
    it { should validate_presence_of(:slug) }
    it { should validate_length_of(:name).is_at_most(255) }

    context 'uniqueness' do
      subject { create(:category) }
      it { should validate_uniqueness_of(:slug) }
    end
  end

  describe 'slug generation' do
    it 'generates slug from name before validation' do
      category = Category.new(name: 'Test Category')
      category.valid?
      expect(category.slug).to eq('test-category')
    end

    it 'does not overwrite existing slug' do
      category = Category.new(name: 'Test Category', slug: 'custom-slug')
      category.valid?
      expect(category.slug).to eq('custom-slug')
    end

    it 'handles special characters in name' do
      category = Category.new(name: 'Tài chính & Đầu tư')
      category.valid?
      expect(category.slug).to match(/^tai-chinh/)
    end
  end
end
