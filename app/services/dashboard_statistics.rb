class DashboardStatistics
  def call
    {
      total_orders: total_orders,
      pending_orders: pending_orders,
      total_revenue: total_revenue,
      total_products: total_products,
      low_stock_count: low_stock_count,
      out_of_stock_count: out_of_stock_count,
      today_orders: today_orders,
      today_revenue: today_revenue
    }
  end

  private

  def total_orders
    Order.count
  end

  def pending_orders
    Order.where(order_status: 'pending').count
  end

  def total_revenue
    Order.where(order_status: 'delivered').sum(:total_amount)
  end

  def total_products
    Product.count
  end

  def low_stock_count
    Product.published.where('stock_quantity > 0 AND stock_quantity <= 10').count
  end

  def out_of_stock_count
    Product.published.where(stock_quantity: 0).count
  end

  def today_orders
    Order.where('created_at >= ?', Time.zone.today).count
  end

  def today_revenue
    Order.where(order_status: 'delivered')
         .where('created_at >= ?', Time.zone.today)
         .sum(:total_amount)
  end
end
