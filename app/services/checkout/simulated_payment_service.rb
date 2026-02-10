module Checkout
  class SimulatedPaymentService
    def initialize(order)
      @order = order
    end

    def call
      # Simulate payment processing
      # In a real application, this would integrate with a payment gateway
      # For MVP, we'll always return success

      # Simulate processing delay
      sleep(0.1) if Rails.env.test?

      # Always successful for MVP
      { success: true, transaction_id: generate_transaction_id }
    end

    private

    def generate_transaction_id
      "TXN-#{Time.current.strftime('%Y%m%d%H%M%S')}-#{SecureRandom.hex(4)}"
    end
  end
end
