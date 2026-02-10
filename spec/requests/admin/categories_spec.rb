require 'rails_helper'

RSpec.describe 'Admin::Categories', type: :request do
  let(:admin) { create(:admin_user) }

  before { sign_in admin }

  describe 'GET /admin/categories' do
    let!(:category1) { create(:category, name: 'Electronics') }
    let!(:category2) { create(:category, name: 'Clothing') }

    it 'returns success' do
      get admin_categories_path
      expect(response).to have_http_status(:success)
    end

    it 'displays all categories' do
      get admin_categories_path
      expect(response.body).to include('Electronics')
      expect(response.body).to include('Clothing')
    end

    it 'shows product count for each category' do
      create_list(:product, 3, category: category1, published: true)
      create_list(:product, 2, category: category2, published: true)

      get admin_categories_path
      expect(response.body).to include('3 products')
      expect(response.body).to include('2 products')
    end
  end

  describe 'GET /admin/categories/:id' do
    let(:category) { create(:category, name: 'Electronics', description: 'Electronic devices') }

    it 'returns success' do
      get admin_category_path(category)
      expect(response).to have_http_status(:success)
    end

    it 'displays category details' do
      get admin_category_path(category)
      expect(response.body).to include('Electronics')
      expect(response.body).to include('Electronic devices')
    end
  end

  describe 'GET /admin/categories/new' do
    it 'returns success' do
      get new_admin_category_path
      expect(response).to have_http_status(:success)
    end

    it 'displays category form' do
      get new_admin_category_path
      expect(response.body).to include('New Category')
    end
  end

  describe 'POST /admin/categories' do
    context 'with valid params' do
      let(:valid_params) do
        {
          category: {
            name: 'Books',
            description: 'All kinds of books'
          }
        }
      end

      it 'creates a new category' do
        expect do
          post admin_categories_path, params: valid_params
        end.to change(Category, :count).by(1)
      end

      it 'generates slug automatically' do
        post admin_categories_path, params: valid_params
        category = Category.last
        expect(category.slug).to eq('books')
      end

      it 'shows success message' do
        post admin_categories_path, params: valid_params
        expect(flash[:notice]).to match(/successfully created/i)
      end

      it 'redirects to categories index' do
        post admin_categories_path, params: valid_params
        expect(response).to redirect_to(admin_categories_path)
      end
    end

    context 'with invalid params' do
      let(:invalid_params) do
        {
          category: {
            name: '',
            description: 'Test'
          }
        }
      end

      it 'does not create a category' do
        expect do
          post admin_categories_path, params: invalid_params
        end.not_to change(Category, :count)
      end

      it 'renders new template' do
        post admin_categories_path, params: invalid_params
        expect(response).to have_http_status(:unprocessable_entity)
      end

      it 'displays error messages' do
        post admin_categories_path, params: invalid_params
        expect(response.body).to match(/can(&#39;|')t be blank/)
      end
    end
  end

  describe 'GET /admin/categories/:id/edit' do
    let(:category) { create(:category) }

    it 'returns success' do
      get edit_admin_category_path(category)
      expect(response).to have_http_status(:success)
    end

    it 'displays edit form with current values' do
      get edit_admin_category_path(category)
      expect(response.body).to include(category.name)
    end
  end

  describe 'PATCH /admin/categories/:id' do
    let(:category) { create(:category, name: 'Old Name') }

    context 'with valid params' do
      let(:valid_params) do
        {
          category: {
            name: 'New Name',
            description: 'Updated description'
          }
        }
      end

      it 'updates the category' do
        patch admin_category_path(category), params: valid_params
        category.reload
        expect(category.name).to eq('New Name')
        expect(category.description).to eq('Updated description')
      end

      it 'updates slug when name changes' do
        patch admin_category_path(category), params: valid_params
        category.reload
        expect(category.slug).to eq('new-name')
      end

      it 'shows success message' do
        patch admin_category_path(category), params: valid_params
        expect(flash[:notice]).to match(/successfully updated/i)
      end

      it 'redirects to categories index' do
        patch admin_category_path(category), params: valid_params
        expect(response).to redirect_to(admin_categories_path)
      end
    end

    context 'with invalid params' do
      let(:invalid_params) do
        {
          category: {
            name: ''
          }
        }
      end

      it 'does not update the category' do
        patch admin_category_path(category), params: invalid_params
        category.reload
        expect(category.name).to eq('Old Name')
      end

      it 'renders edit template' do
        patch admin_category_path(category), params: invalid_params
        expect(response).to have_http_status(:unprocessable_entity)
      end
    end
  end

  describe 'DELETE /admin/categories/:id' do
    let!(:category) { create(:category) }

    context 'when category has no products' do
      it 'destroys the category' do
        expect do
          delete admin_category_path(category)
        end.to change(Category, :count).by(-1)
      end

      it 'shows success message' do
        delete admin_category_path(category)
        expect(flash[:notice]).to match(/successfully deleted/i)
      end

      it 'redirects to categories index' do
        delete admin_category_path(category)
        expect(response).to redirect_to(admin_categories_path)
      end
    end

    context 'when category has products' do
      let!(:product) { create(:product, category: category) }

      it 'prevents deletion' do
        expect do
          delete admin_category_path(category)
        end.not_to change(Category, :count)
      end

      it 'shows error message' do
        delete admin_category_path(category)
        expect(flash[:alert]).to match(/cannot delete.*has products/i)
      end
    end
  end

  context 'when not authenticated' do
    before { sign_out admin }

    it 'redirects to login' do
      get admin_categories_path
      expect(response).to redirect_to(new_admin_user_session_path)
    end
  end
end
