module Admin
  class DashboardController < BaseController
    def index
      @statistics = DashboardStatistics.new.call
      @recent_orders = Order.includes(:order_items)
                            .order(created_at: :desc)
                            .limit(10)
      @low_stock_products = Product.published
                                   .where('stock_quantity <= ?', 10)
                                   .order(stock_quantity: :asc)
                                   .limit(10)
    end
  end
end
