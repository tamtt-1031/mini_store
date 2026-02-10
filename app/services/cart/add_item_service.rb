module Cart
  class AddItemService
    def initialize(cart, product_id, quantity = 1)
      @cart = cart
      @product_id = product_id.to_s
      @quantity = quantity.to_i
    end

    def call
      product = Product.published.find_by(id: @product_id)

      return error_result('Product not available') unless product
      return error_result('Product is out of stock') if product.out_of_stock?

      current_quantity = @cart[@product_id].to_i
      new_quantity = current_quantity + @quantity

      if new_quantity > product.stock_quantity
        return error_result("Only #{product.stock_quantity} items available in stock")
      end

      @cart[@product_id] = new_quantity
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
