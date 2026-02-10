module Checkout
  class ValidateService
    def initialize(cart, params)
      @cart = cart
      @params = params
    end

    def call
      errors = []

      # Validate cart not empty
      if @cart.empty?
        errors << 'Your cart is empty'
        return { success: false, errors: errors }
      end

      # Validate all products exist and have sufficient stock
      @cart.each do |product_id, quantity|
        product = Product.find_by(id: product_id)

        unless product
          errors << 'Product not found'
          next
        end

        errors << "#{product.name} is no longer available" unless product.published?

        if product.stock_quantity < quantity
          errors << "#{product.name}: Only #{product.stock_quantity} items in stock (you have #{quantity} in cart)"
        end
      end

      # Validate customer information
      errors << 'Name is required' if @params[:customer_name].blank?
      errors << 'Email is required' if @params[:customer_email].blank?
      if @params[:customer_email].present? && !valid_email?(@params[:customer_email])
        errors << 'Email format is invalid'
      end
      errors << 'Phone is required' if @params[:customer_phone].blank?
      errors << 'Shipping address is required' if @params[:shipping_address].blank?

      if errors.any?
        { success: false, errors: errors }
      else
        { success: true, errors: [] }
      end
    end

    private

    def valid_email?(email)
      email.match?(URI::MailTo::EMAIL_REGEXP)
    end
  end
end
