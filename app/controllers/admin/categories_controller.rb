module Admin
  class CategoriesController < BaseController
    before_action :set_category, only: %i[show edit update destroy]

    def index
      @categories = Category.includes(:products)
                            .order(:name)
    end

    def show
      @products = @category.products.includes(:category).order(created_at: :desc)
    end

    def new
      @category = Category.new
    end

    def create
      @category = Category.new(category_params)

      if @category.save
        flash[:notice] = 'Category successfully created'
        redirect_to admin_categories_path
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit; end

    def update
      if @category.update(category_params)
        flash[:notice] = 'Category successfully updated'
        redirect_to admin_categories_path
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      if @category.products.exists?
        flash[:alert] = 'Cannot delete category that has products. Please reassign or delete products first.'
      else
        @category.destroy
        flash[:notice] = 'Category successfully deleted'
      end
      redirect_to admin_categories_path
    end

    private

    def set_category
      @category = Category.find(params[:id])
    end

    def category_params
      params.require(:category).permit(:name, :description)
    end
  end
end
