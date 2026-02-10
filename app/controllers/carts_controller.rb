class CartsController < ApplicationController
  before_action :initialize_cart

  def show
    @cart_items = load_cart_items
    @subtotal = calculate_subtotal
  end

  def add_item
    result = Cart::AddItemService.new(@cart, params[:product_id], params[:quantity].to_i).call

    if result[:success]
      session[:cart] = @cart
      redirect_back fallback_location: root_path, notice: 'Product added to cart successfully!'
    else
      redirect_back fallback_location: root_path, alert: result[:error]
    end
  end

  def update_item
    result = Cart::UpdateItemService.new(@cart, params[:product_id], params[:quantity].to_i).call

    if result[:success]
      session[:cart] = @cart
      redirect_to cart_path, notice: 'Cart updated successfully!'
    else
      redirect_to cart_path, alert: result[:error]
    end
  end

  def remove_item
    Cart::RemoveItemService.new(@cart, params[:product_id]).call

    session[:cart] = @cart
    redirect_to cart_path, notice: 'Item removed from cart!'
  end

  def destroy
    session[:cart] = {}
    redirect_to root_path, notice: 'Cart cleared successfully!'
  end

  private

  def initialize_cart
    session[:cart] ||= {}
    @cart = session[:cart]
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

  def calculate_subtotal
    @cart_items.sum { |item| item[:subtotal] }
  end
end
