module Cart
  class RemoveItemService
    def initialize(cart, product_id)
      @cart = cart
      @product_id = product_id.to_s
    end

    def call
      @cart.delete(@product_id)
      { success: true }
    end
  end
end
