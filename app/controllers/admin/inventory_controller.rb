module Admin
  class InventoryController < BaseController
    before_action :set_product, only: [:adjust]

    def index
      @products = Product.includes(:category)

      # Apply filters
      @products = apply_filters(@products)

      # Pagination
      @pagy, @products = pagy(@products, items: 20)

      # Load categories for filter dropdown
      @categories = Category.all.order(:name)
    end

    def adjust
      adjustment_type = params[:adjustment_type]
      quantity = params[:quantity].to_i
      reason = params[:reason]

      # Validation
      if reason.blank?
        flash[:alert] = 'Reason is required for stock adjustments'
        redirect_to admin_inventory_index_path and return
      end

      # Calculate new stock
      new_stock = case adjustment_type
                  when 'add'
                    @product.stock_quantity + quantity
                  when 'subtract'
                    @product.stock_quantity - quantity
                  when 'set'
                    quantity
                  else
                    @product.stock_quantity
                  end

      # Prevent negative stock
      if new_stock.negative?
        flash[:alert] = 'Stock quantity cannot be negative'
        redirect_to admin_inventory_index_path and return
      end

      # Update with audit trail
      if @product.update(stock_quantity: new_stock)
        # PaperTrail will automatically create version
        flash[:notice] = "Inventory successfully adjusted for #{@product.name}"
      else
        flash[:alert] = "Failed to adjust inventory: #{@product.errors.full_messages.join(', ')}"
      end
      redirect_to admin_inventory_index_path
    end

    private

    def set_product
      @product = Product.find(params[:id])
    end

    def apply_filters(scope)
      # Filter by stock status
      case params[:filter]
      when 'low_stock'
        scope = scope.low_stock
      when 'out_of_stock'
        scope = scope.out_of_stock
      when 'in_stock'
        scope = scope.in_stock
      end

      # Filter by category
      scope = scope.where(category_id: params[:category_id]) if params[:category_id].present?

      scope.order(stock_quantity: :asc, name: :asc)
    end
  end
end
