class HomeController < ApplicationController
  def index
    @categories = Category.includes(products: :images_attachments).order(:name)
    @featured_products = Product.published.in_stock.order('RAND()').limit(8)
  end
end
