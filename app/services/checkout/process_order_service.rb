module Checkout
  class ProcessOrderService
    def initialize(cart, customer_params)
      @cart = cart
      @customer_params = customer_params
    end

    def call
      order = nil

      ActiveRecord::Base.transaction do
        # Lock products to prevent race conditions
        product_ids = @cart.keys
        products = Product.lock.where(id: product_ids).index_by { |p| p.id.to_s }

        # Validate stock again within transaction
        @cart.each do |product_id, quantity|
          product = products[product_id]

          raise ActiveRecord::Rollback, 'Product not found' unless product

          raise ActiveRecord::Rollback, "Insufficient stock for #{product.name}" if product.stock_quantity < quantity
        end

        # Create order
        total_amount = calculate_total(products)

        order = Order.create!(
          customer_name: @customer_params[:customer_name],
          customer_email: @customer_params[:customer_email],
          customer_phone: @customer_params[:customer_phone],
          shipping_address: @customer_params[:shipping_address],
          total_amount: total_amount,
          payment_status: 'pending',
          order_status: 'pending'
        )

        # Create order items and decrement stock
        @cart.each do |product_id, quantity|
          product = products[product_id]

          OrderItem.create!(
            order: order,
            product: product,
            quantity: quantity
          )

          product.decrement!(:stock_quantity, quantity)
        end

        # Simulate payment processing
        payment_result = Checkout::SimulatedPaymentService.new(order).call

        raise ActiveRecord::Rollback, payment_result[:error] unless payment_result[:success]

        order.update!(payment_status: 'paid')
      end

      if order&.persisted? && order.payment_status == 'paid'
        { success: true, order: order }
      else
        { success: false, error: 'Failed to process order. Please try again.' }
      end
    rescue StandardError => e
      { success: false, error: e.message }
    end

    private

    def calculate_total(products)
      @cart.sum do |product_id, quantity|
        product = products[product_id]
        product ? product.price * quantity : 0
      end
    end
  end
end
