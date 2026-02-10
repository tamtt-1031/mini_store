class CategoriesController < ApplicationController
  def show
    @category = Category.find_by!(slug: params[:slug])
    @pagy, @products = pagy(@category.products.published.includes(:category).order(created_at: :desc), items: 25)
  end
end
