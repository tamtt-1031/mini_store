module Admin
  class ProductsController < BaseController
    before_action :set_product, only: %i[show edit update destroy toggle_publish]

    def index
      @products = Product.includes(:category)
                         .order(created_at: :desc)

      # Search
      @products = @products.where('name LIKE ?', "%#{params[:search]}%") if params[:search].present?

      # Filter by status
      if params[:status].present?
        @products = case params[:status]
                    when 'published'
                      @products.published
                    when 'draft'
                      @products.unpublished
                    else
                      @products
                    end
      end

      # Filter by category
      @products = @products.where(category_id: params[:category_id]) if params[:category_id].present?

      # Pagination
      @pagy, @products = pagy(@products, items: 20)
    end

    def show; end

    def new
      @product = Product.new
      @categories = Category.order(:name)
    end

    def create
      @product = Product.new(product_params)

      if @product.save
        redirect_to admin_products_path, notice: 'Product was successfully created.'
      else
        @categories = Category.order(:name)
        render :new, status: :unprocessable_entity
      end
    end

    def edit
      @categories = Category.order(:name)
    end

    def update
      if @product.update(product_params)
        redirect_to admin_products_path, notice: 'Product was successfully updated.'
      else
        @categories = Category.order(:name)
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      if @product.order_items.exists?
        redirect_to admin_products_path, alert: 'Cannot delete product with existing orders.'
      elsif @product.destroy
        redirect_to admin_products_path, notice: 'Product was successfully deleted.'
      else
        redirect_to admin_products_path, alert: 'Failed to delete product.'
      end
    end

    def toggle_publish
      @product.update(published: !@product.published)
      status_text = @product.published? ? 'published' : 'unpublished'
      redirect_to admin_products_path, notice: "Product status updated to #{status_text}."
    end

    private

    def set_product
      @product = Product.find(params[:id])
    end

    def product_params
      params.require(:product).permit(
        :name,
        :description,
        :price,
        :stock_quantity,
        :category_id,
        :published,
        images: []
      )
    end
  end
end
