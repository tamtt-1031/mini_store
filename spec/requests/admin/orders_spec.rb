require 'rails_helper'

RSpec.describe 'Admin::Orders', type: :request do
  let(:admin) { create(:admin_user) }
  let(:category) { create(:category) }

  before { sign_in admin }

  describe 'GET /admin/orders' do
    let!(:order1) { create(:order, order_number: 'ORD-001', order_status: 'pending') }
    let!(:order2) { create(:order, order_number: 'ORD-002', order_status: 'delivered') }

    it 'returns success' do
      get admin_orders_path
      expect(response).to have_http_status(:success)
    end

    it 'displays all orders' do
      get admin_orders_path
      expect(response.body).to include('ORD-001')
      expect(response.body).to include('ORD-002')
    end

    it 'paginates orders' do
      create_list(:order, 25)
      get admin_orders_path

      expect(response.body).to match(%r{<span class="page active">1</span>})
      expect(response.body).to include('Next')
    end

    context 'with status filter' do
      it 'shows only pending orders' do
        get admin_orders_path, params: { status: 'pending' }

        expect(response.body).to include('ORD-001')
        expect(response.body).not_to include('ORD-002')
      end

      it 'shows only delivered orders' do
        get admin_orders_path, params: { status: 'delivered' }

        expect(response.body).to include('ORD-002')
        expect(response.body).not_to include('ORD-001')
      end
    end

    context 'with search' do
      it 'searches by order number' do
        get admin_orders_path, params: { search: 'ORD-001' }

        expect(response.body).to include('ORD-001')
        expect(response.body).not_to include('ORD-002')
      end

      it 'searches by customer name' do
        create(:order, customer_name: 'John Doe')
        get admin_orders_path, params: { search: 'John' }

        expect(response.body).to include('John Doe')
      end

      it 'searches by customer email' do
        create(:order, customer_email: 'john@example.com')
        get admin_orders_path, params: { search: 'john@example' }

        expect(response.body).to include('john@example.com')
      end
    end
  end

  describe 'GET /admin/orders/:id' do
    let(:product) { create(:product, category: category, name: 'Test Product', price: 100) }
    let(:order) { create(:order, order_number: 'ORD-123') }
    let!(:order_item) { create(:order_item, order: order, product: product, quantity: 2) }

    it 'returns success' do
      get admin_order_path(order)
      expect(response).to have_http_status(:success)
    end

    it 'displays order details' do
      get admin_order_path(order)
      expect(response.body).to include('ORD-123')
      expect(response.body).to include(order.customer_name)
      expect(response.body).to include(order.customer_email)
    end

    it 'displays order items' do
      get admin_order_path(order)
      expect(response.body).to include('Test Product')
      expect(response.body).to include('2') # quantity
    end
  end

  describe 'PATCH /admin/orders/:id/update_status' do
    let(:order) { create(:order, order_status: 'pending') }

    context 'with valid status' do
      it 'updates order status to processing' do
        patch update_status_admin_order_path(order), params: { order_status: 'processing' }
        order.reload
        expect(order.order_status).to eq('processing')
      end

      it 'updates order status to shipped' do
        patch update_status_admin_order_path(order), params: { order_status: 'shipped' }
        order.reload
        expect(order.order_status).to eq('shipped')
      end

      it 'updates order status to delivered' do
        patch update_status_admin_order_path(order), params: { order_status: 'delivered' }
        order.reload
        expect(order.order_status).to eq('delivered')
      end

      it 'updates order status to cancelled' do
        patch update_status_admin_order_path(order), params: { order_status: 'cancelled' }
        order.reload
        expect(order.order_status).to eq('cancelled')
      end

      it 'shows success message' do
        patch update_status_admin_order_path(order), params: { order_status: 'processing' }
        expect(flash[:notice]).to match(/status updated/i)
      end

      it 'redirects back' do
        patch update_status_admin_order_path(order), params: { order_status: 'processing' }
        expect(response).to redirect_to(admin_order_path(order))
      end
    end

    context 'with invalid status' do
      it 'does not update status' do
        patch update_status_admin_order_path(order), params: { order_status: 'invalid_status' }
        order.reload
        expect(order.order_status).to eq('pending')
      end

      it 'shows error message' do
        patch update_status_admin_order_path(order), params: { order_status: 'invalid_status' }
        expect(flash[:alert]).to be_present
      end
    end
  end

  context 'when not authenticated' do
    before { sign_out admin }

    it 'redirects to login' do
      get admin_orders_path
      expect(response).to redirect_to(new_admin_user_session_path)
    end
  end
end
