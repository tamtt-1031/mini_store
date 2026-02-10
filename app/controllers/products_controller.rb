class ProductsController < ApplicationController
  def index
    @pagy, @products = pagy(Product.published.includes(:category).order(created_at: :desc), items: 25)
  end

  def show
    @product = Product.published.includes(:category).find(params[:id])
  end
end
