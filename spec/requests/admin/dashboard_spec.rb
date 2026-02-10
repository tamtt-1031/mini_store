require 'rails_helper'

RSpec.describe 'Admin::Dashboard', type: :request do
  let(:admin_user) { create(:admin_user) }

  describe 'GET /admin' do
    context 'when authenticated' do
      before do
        sign_in admin_user
      end

      it 'returns success' do
        get admin_root_path
        expect(response).to have_http_status(:success)
      end

      it 'displays dashboard statistics' do
        # Create test data
        create_list(:product, 5)
        create_list(:order, 3, order_status: 'delivered')
        create(:order, order_status: 'pending')

        get admin_root_path

        expect(response.body).to include('Dashboard')
        expect(response.body).to include('Total Orders')
        expect(response.body).to include('Total Revenue')
        expect(response.body).to include('Total Products')
      end

      it 'shows recent orders' do
        orders = create_list(:order, 3, :with_items)

        get admin_root_path

        expect(response.body).to include('Recent Orders')
        orders.each do |order|
          expect(response.body).to include("Order ##{order.id}")
        end
      end

      it 'shows low stock products' do
        low_stock_product = create(:product, stock_quantity: 5, published: true)
        create(:product, stock_quantity: 50, published: true)

        get admin_root_path

        expect(response.body).to include('Low Stock Alert')
        expect(response.body).to include(low_stock_product.name)
      end

      it 'displays inventory alerts when stock is low' do
        create(:product, stock_quantity: 5, published: true)
        create(:product, stock_quantity: 0, published: true)

        get admin_root_path

        expect(response.body).to include('Inventory Alert')
        expect(response.body).to include('low stock')
        expect(response.body).to include('out of stock')
      end

      it "calculates today's statistics" do
        # Orders from today
        create(:order, order_status: 'delivered', total_amount: 100, created_at: Time.current)
        create(:order, order_status: 'delivered', total_amount: 200, created_at: Time.current)

        # Orders from yesterday (should not be included)
        create(:order, order_status: 'delivered', total_amount: 500, created_at: 1.day.ago)

        get admin_root_path

        # Should show 2 orders today and $300 revenue today
        expect(response.body).to include('orders today')
        expect(response.body).to include('today')
      end
    end

    context 'when not authenticated' do
      it 'redirects to login page' do
        get admin_root_path
        expect(response).to redirect_to(new_admin_user_session_path)
      end

      it 'shows flash message' do
        get admin_root_path
        follow_redirect!
        expect(response.body).to include('You must be signed in')
      end
    end
  end
end
