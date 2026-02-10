require 'rails_helper'

RSpec.describe 'Admin::Products', type: :request do
  let(:admin_user) { create(:admin_user) }
  let(:category) { create(:category) }
  let(:product) { create(:product, category: category) }

  before do
    sign_in admin_user
  end

  describe 'GET /admin/products' do
    it 'returns success' do
      get admin_products_path
      expect(response).to have_http_status(:success)
    end

    it 'displays all products' do
      products = create_list(:product, 3, category: category)
      get admin_products_path

      products.each do |product|
        expect(response.body).to include(product.name)
      end
    end

    it 'shows published status' do
      published = create(:product, published: true, category: category)
      draft = create(:product, published: false, category: category)

      get admin_products_path

      expect(response.body).to include(published.name)
      expect(response.body).to include(draft.name)
    end

    it 'paginates products' do
      create_list(:product, 25, category: category)
      get admin_products_path

      expect(response.body).to include('pagination')
    end
  end

  describe 'GET /admin/products/:id' do
    it 'returns success' do
      get admin_product_path(product)
      expect(response).to have_http_status(:success)
    end

    it 'displays product details' do
      get admin_product_path(product)

      expect(response.body).to include(product.name)
      expect(response.body).to include(product.description)
      expect(response.body).to include(product.price.to_s)
    end
  end

  describe 'GET /admin/products/new' do
    it 'returns success' do
      get new_admin_product_path
      expect(response).to have_http_status(:success)
    end

    it 'displays product form' do
      get new_admin_product_path

      expect(response.body).to include('Name')
      expect(response.body).to include('Description')
      expect(response.body).to include('Price')
      expect(response.body).to include('Stock')
    end
  end

  describe 'POST /admin/products' do
    context 'with valid params' do
      let(:valid_params) do
        {
          product: {
            name: 'New Product',
            description: 'Product description',
            price: 99.99,
            stock_quantity: 10,
            category_id: category.id,
            published: true
          }
        }
      end

      it 'creates a new product' do
        expect do
          post admin_products_path, params: valid_params
        end.to change(Product, :count).by(1)
      end

      it 'redirects to products index' do
        post admin_products_path, params: valid_params
        expect(response).to redirect_to(admin_products_path)
      end

      it 'shows success message' do
        post admin_products_path, params: valid_params
        follow_redirect!
        expect(response.body).to include('successfully created')
      end
    end

    context 'with invalid params' do
      let(:invalid_params) do
        {
          product: {
            name: '',
            price: -10,
            stock_quantity: -5
          }
        }
      end

      it 'does not create a product' do
        expect do
          post admin_products_path, params: invalid_params
        end.not_to change(Product, :count)
      end

      it 'renders new template' do
        post admin_products_path, params: invalid_params
        expect(response).to have_http_status(:unprocessable_entity)
      end

      it 'displays error messages' do
        post admin_products_path, params: invalid_params
        expect(response.body).to match(/can(&#39;|')t be blank/)
      end
    end
  end

  describe 'GET /admin/products/:id/edit' do
    it 'returns success' do
      get edit_admin_product_path(product)
      expect(response).to have_http_status(:success)
    end

    it 'displays edit form with current values' do
      get edit_admin_product_path(product)

      expect(response.body).to include(product.name)
      expect(response.body).to include(product.description)
    end
  end

  describe 'PATCH /admin/products/:id' do
    context 'with valid params' do
      let(:new_attributes) do
        {
          product: {
            name: 'Updated Name',
            price: 149.99
          }
        }
      end

      it 'updates the product' do
        patch admin_product_path(product), params: new_attributes
        product.reload
        expect(product.name).to eq('Updated Name')
        expect(product.price).to eq(149.99)
      end

      it 'redirects to products index' do
        patch admin_product_path(product), params: new_attributes
        expect(response).to redirect_to(admin_products_path)
      end

      it 'shows success message' do
        patch admin_product_path(product), params: new_attributes
        follow_redirect!
        expect(response.body).to include('successfully updated')
      end
    end

    context 'with invalid params' do
      let(:invalid_attributes) do
        {
          product: {
            name: '',
            price: -10
          }
        }
      end

      it 'does not update the product' do
        original_name = product.name
        patch admin_product_path(product), params: invalid_attributes
        product.reload
        expect(product.name).to eq(original_name)
      end

      it 'renders edit template' do
        patch admin_product_path(product), params: invalid_attributes
        expect(response).to have_http_status(:unprocessable_entity)
      end
    end
  end

  describe 'DELETE /admin/products/:id' do
    it 'destroys the product' do
      product_to_delete = create(:product, category: category)
      expect do
        delete admin_product_path(product_to_delete)
      end.to change(Product, :count).by(-1)
    end

    it 'redirects to products index' do
      delete admin_product_path(product)
      expect(response).to redirect_to(admin_products_path)
    end

    it 'shows success message' do
      delete admin_product_path(product)
      follow_redirect!
      expect(response.body).to include('successfully deleted')
    end

    context 'when product has orders' do
      it 'prevents deletion' do
        order = create(:order, :with_items)
        product_with_orders = order.order_items.first.product

        expect do
          delete admin_product_path(product_with_orders)
        end.not_to change(Product, :count)
      end
    end
  end

  describe 'PATCH /admin/products/:id/toggle_publish' do
    it 'publishes an unpublished product' do
      unpublished = create(:product, published: false, category: category)
      patch toggle_publish_admin_product_path(unpublished)
      unpublished.reload
      expect(unpublished.published).to be true
    end

    it 'unpublishes a published product' do
      published = create(:product, published: true, category: category)
      patch toggle_publish_admin_product_path(published)
      published.reload
      expect(published.published).to be false
    end

    it 'redirects back' do
      patch toggle_publish_admin_product_path(product)
      expect(response).to redirect_to(admin_products_path)
    end

    it 'shows success message' do
      patch toggle_publish_admin_product_path(product)
      follow_redirect!
      expect(response.body).to include('status updated')
    end
  end

  describe 'Search and filter' do
    before do
      create(:product, name: 'Red Shirt', published: true, category: category)
      create(:product, name: 'Blue Pants', published: false, category: category)
    end

    it 'searches by name' do
      get admin_products_path, params: { search: 'Red' }

      expect(response.body).to include('Red Shirt')
      expect(response.body).not_to include('Blue Pants')
    end

    it 'filters by published status' do
      get admin_products_path, params: { status: 'published' }

      expect(response.body).to include('Red Shirt')
      expect(response.body).not_to include('Blue Pants')
    end

    it 'filters by category' do
      other_category = create(:category, name: 'Other')
      create(:product, name: 'Other Product', category: other_category)

      get admin_products_path, params: { category_id: category.id }

      expect(response.body).to include('Red Shirt')
      expect(response.body).not_to include('Other Product')
    end
  end

  describe 'when not authenticated' do
    before do
      sign_out admin_user
    end

    it 'redirects to login' do
      get admin_products_path
      expect(response).to redirect_to(new_admin_user_session_path)
    end
  end
end
