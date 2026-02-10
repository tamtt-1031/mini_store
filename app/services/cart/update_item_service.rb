module Cart
  class UpdateItemService
    def initialize(cart, product_id, quantity)
      @cart = cart
      @product_id = product_id.to_s
      @quantity = quantity.to_i
    end

    def call
      return error_result('Item not in cart') unless @cart[@product_id]

      # Remove item if quantity is 0 or negative
      if @quantity <= 0
        @cart.delete(@product_id)
        return success_result
      end

      product = Product.find_by(id: @product_id)
      return error_result('Product not found') unless product

      if @quantity > product.stock_quantity
        return error_result("Only #{product.stock_quantity} items available in stock")
      end

      @cart[@product_id] = @quantity
      success_result
    end

    private

    def success_result
      { success: true }
    end

    def error_result(message)
      { success: false, error: message }
    end
  end
end
