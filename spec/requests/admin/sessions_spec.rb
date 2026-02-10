require 'rails_helper'

RSpec.describe 'Admin::Sessions', type: :request do
  let(:admin_user) { create(:admin_user, email: 'admin@ministore.com', password: 'Password123!') }

  describe 'GET /admin/login' do
    it 'returns success' do
      get new_admin_user_session_path
      expect(response).to have_http_status(:success)
    end

    it 'displays the login form' do
      get new_admin_user_session_path
      expect(response.body).to include('Sign in')
    end
  end

  describe 'POST /admin/login' do
    context 'with valid credentials' do
      it 'logs in the admin' do
        post admin_user_session_path, params: {
          admin_user: {
            email: admin_user.email,
            password: 'Password123!'
          }
        }
        expect(response).to redirect_to(admin_root_path)
      end

      it 'sets the admin session' do
        post admin_user_session_path, params: {
          admin_user: {
            email: admin_user.email,
            password: 'Password123!'
          }
        }
        expect(controller.current_admin_user).to eq(admin_user)
      end
    end

    context 'with invalid credentials' do
      it 'does not log in the admin' do
        post admin_user_session_path, params: {
          admin_user: {
            email: admin_user.email,
            password: 'wrongpassword'
          }
        }
        expect(response).to have_http_status(:unprocessable_entity)
      end

      it 'displays error message' do
        post admin_user_session_path, params: {
          admin_user: {
            email: admin_user.email,
            password: 'wrongpassword'
          }
        }
        expect(response.body).to include('Invalid Email or password')
      end
    end
  end

  describe 'DELETE /admin/logout' do
    before do
      sign_in admin_user
    end

    it 'logs out the admin' do
      delete destroy_admin_user_session_path
      expect(response).to redirect_to(root_path)
    end

    it 'clears the admin session' do
      delete destroy_admin_user_session_path
      expect(controller.current_admin_user).to be_nil
    end
  end

  describe 'Unauthorized access' do
    it 'redirects to login when accessing admin area without authentication' do
      get admin_root_path
      expect(response).to redirect_to(new_admin_user_session_path)
    end
  end

  describe 'Session timeout' do
    xit 'expires after configured timeout period' do
      # Skip: Session timeout requires additional Devise configuration
      # This is tested through system tests instead
      sign_in admin_user

      # Simulate session timeout (Devise default is 30 minutes)
      Timecop.travel(31.minutes.from_now) do
        get admin_root_path
        expect(response).to redirect_to(new_admin_user_session_path)
      end
    end
  end
end
