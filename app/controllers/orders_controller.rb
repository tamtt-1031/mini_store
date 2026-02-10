class OrdersController < ApplicationController
  before_action :initialize_cart
  before_action :validate_cart_not_empty, only: %i[new create]

  def new
    @order = Order.new
    @cart_items = load_cart_items
    @total = calculate_total
  end

  def create
    @order = Order.new(order_params)

    # Validate cart and customer info
    validation_result = Checkout::ValidateService.new(@cart, order_params).call

    unless validation_result[:success]
      @cart_items = load_cart_items
      @total = calculate_total
      flash.now[:alert] = validation_result[:errors].join(', ')
      render :new, status: :unprocessable_entity
      return
    end

    # Process order
    result = Checkout::ProcessOrderService.new(@cart, order_params).call

    if result[:success]
      session[:cart] = {}
      redirect_to confirmation_order_path(result[:order]), notice: 'Order placed successfully!'
    else
      @cart_items = load_cart_items
      @total = calculate_total
      flash.now[:alert] = result[:error]
      render :new, status: :unprocessable_entity
    end
  end

  def confirmation
    @order = Order.find(params[:id])
  end

  private

  def initialize_cart
    session[:cart] ||= {}
    @cart = session[:cart]
  end

  def validate_cart_not_empty
    return unless @cart.empty?

    redirect_to cart_path, alert: 'Your cart is empty. Add some products before checkout.'
  end

  def load_cart_items
    return [] if @cart.empty?

    product_ids = @cart.keys
    products = Product.where(id: product_ids).includes(:category).index_by(&:id)

    @cart.map do |product_id, quantity|
      product = products[product_id.to_i]
      next unless product

      {
        product: product,
        quantity: quantity,
        subtotal: product.price * quantity
      }
    end.compact
  end

  def calculate_total
    @cart_items.sum { |item| item[:subtotal] }
  end

  def order_params
    params.require(:order).permit(:customer_name, :customer_email, :customer_phone, :shipping_address)
  end
end
