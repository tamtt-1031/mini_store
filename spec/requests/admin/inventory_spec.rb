require 'rails_helper'

RSpec.describe 'Admin::Inventory', type: :request do
  let(:admin) { create(:admin_user) }
  let(:category) { create(:category) }

  before { sign_in admin }

  describe 'GET /admin/inventory' do
    context 'with products in stock' do
      let!(:in_stock_product) { create(:product, category: category, stock_quantity: 50, published: true) }
      let!(:low_stock_product) { create(:product, category: category, stock_quantity: 8, published: true) }
      let!(:out_of_stock_product) { create(:product, category: category, stock_quantity: 0, published: true) }

      it 'returns success' do
        get admin_inventory_index_path
        expect(response).to have_http_status(:success)
      end

      it 'displays all products with inventory info' do
        get admin_inventory_index_path
        expect(response.body).to include(in_stock_product.name)
        expect(response.body).to include(low_stock_product.name)
        expect(response.body).to include(out_of_stock_product.name)
      end

      it 'paginates products' do
        create_list(:product, 25, category: category, published: true)
        get admin_inventory_index_path

        # Check for pagination controls (Pagy format)
        expect(response.body).to match(%r{<span class="page active">1</span>})
        expect(response.body).to include('Next')
      end
    end

    context 'with low stock filter' do
      let!(:in_stock_product) { create(:product, category: category, stock_quantity: 50, published: true) }
      let!(:low_stock_product) { create(:product, category: category, stock_quantity: 5, published: true) }

      it 'shows only low stock products' do
        get admin_inventory_index_path, params: { filter: 'low_stock' }

        expect(response.body).to include(low_stock_product.name)
        expect(response.body).not_to include(in_stock_product.name)
      end
    end

    context 'with out of stock filter' do
      let!(:in_stock_product) { create(:product, category: category, stock_quantity: 50, published: true) }
      let!(:out_of_stock_product) { create(:product, category: category, stock_quantity: 0, published: true) }

      it 'shows only out of stock products' do
        get admin_inventory_index_path, params: { filter: 'out_of_stock' }

        expect(response.body).to include(out_of_stock_product.name)
        expect(response.body).not_to include(in_stock_product.name)
      end
    end

    context 'with category filter' do
      let(:electronics) { create(:category, name: 'Electronics') }
      let(:clothing) { create(:category, name: 'Clothing') }
      let!(:electronics_product) { create(:product, category: electronics, published: true) }
      let!(:clothing_product) { create(:product, category: clothing, published: true) }

      it 'shows only products from selected category' do
        get admin_inventory_index_path, params: { category_id: electronics.id }

        expect(response.body).to include(electronics_product.name)
        expect(response.body).not_to include(clothing_product.name)
      end
    end
  end

  describe 'PATCH /admin/inventory/:id/adjust' do
    let(:product) { create(:product, category: category, stock_quantity: 50) }

    context 'with valid adjustment' do
      let(:valid_params) do
        {
          adjustment_type: 'add',
          quantity: 10,
          reason: 'New stock arrival'
        }
      end

      it 'increases stock quantity' do
        expect do
          patch adjust_admin_inventory_path(product), params: valid_params
        end.to change { product.reload.stock_quantity }.from(50).to(60)
      end

      it 'creates an audit log' do
        expect do
          patch adjust_admin_inventory_path(product), params: valid_params
        end.to change { product.versions.count }.by(1)
      end

      it 'shows success message' do
        patch adjust_admin_inventory_path(product), params: valid_params
        expect(flash[:notice]).to match(/successfully adjusted/i)
      end

      it 'redirects to inventory index' do
        patch adjust_admin_inventory_path(product), params: valid_params
        expect(response).to redirect_to(admin_inventory_index_path)
      end
    end

    context 'with subtract adjustment' do
      let(:subtract_params) do
        {
          adjustment_type: 'subtract',
          quantity: 10,
          reason: 'Damaged goods'
        }
      end

      it 'decreases stock quantity' do
        expect do
          patch adjust_admin_inventory_path(product), params: subtract_params
        end.to change { product.reload.stock_quantity }.from(50).to(40)
      end
    end

    context 'with set adjustment' do
      let(:set_params) do
        {
          adjustment_type: 'set',
          quantity: 100,
          reason: 'Physical count correction'
        }
      end

      it 'sets stock quantity to exact value' do
        expect do
          patch adjust_admin_inventory_path(product), params: set_params
        end.to change { product.reload.stock_quantity }.from(50).to(100)
      end
    end

    context 'with invalid adjustment' do
      let(:invalid_params) do
        {
          adjustment_type: 'subtract',
          quantity: 100,
          reason: 'Test'
        }
      end

      it 'prevents negative stock' do
        expect do
          patch adjust_admin_inventory_path(product), params: invalid_params
        end.not_to(change { product.reload.stock_quantity })
      end

      it 'shows error message' do
        patch adjust_admin_inventory_path(product), params: invalid_params
        expect(flash[:alert]).to match(/cannot be negative/i)
      end
    end

    context 'without reason' do
      let(:params_without_reason) do
        {
          adjustment_type: 'add',
          quantity: 10
        }
      end

      it 'shows validation error' do
        patch adjust_admin_inventory_path(product), params: params_without_reason
        expect(flash[:alert]).to match(/reason.*required/i)
      end
    end
  end

  context 'when not authenticated' do
    before { sign_out admin }

    it 'redirects to login' do
      get admin_inventory_index_path
      expect(response).to redirect_to(new_admin_user_session_path)
    end
  end
end
