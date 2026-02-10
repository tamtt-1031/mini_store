module Admin
  class OrdersController < BaseController
    before_action :set_order, only: %i[show update_status]

    def index
      @orders = Order.includes(:order_items)

      # Apply search
      if params[:search].present?
        search_term = "%#{params[:search]}%"
        @orders = @orders.where(
          'order_number LIKE ? OR customer_name LIKE ? OR customer_email LIKE ?',
          search_term, search_term, search_term
        )
      end

      # Apply status filter
      @orders = @orders.where(order_status: params[:status]) if params[:status].present?

      # Pagination
      @pagy, @orders = pagy(@orders.order(created_at: :desc), items: 20)
    end

    def show
      @order_items = @order.order_items.includes(:product)
    end

    def update_status
      new_status = params[:order_status]

      # Validate status
      valid_statuses = %w[pending processing shipped delivered cancelled]
      unless valid_statuses.include?(new_status)
        flash[:alert] = 'Invalid order status'
        redirect_to admin_order_path(@order) and return
      end

      if @order.update(order_status: new_status)
        flash[:notice] = "Order status updated to #{new_status}"
      else
        flash[:alert] = 'Failed to update order status'
      end
      redirect_to admin_order_path(@order)
    end

    private

    def set_order
      @order = Order.find(params[:id])
    end
  end
end
