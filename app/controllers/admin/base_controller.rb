module Admin
  class BaseController < ApplicationController
    layout 'admin'

    before_action :authenticate_admin_user!

    # Override Devise helper to use admin authentication
    def authenticate_admin_user!
      return if admin_user_signed_in?

      flash[:alert] = 'You must be signed in as an admin to access this page.'
      redirect_to new_admin_user_session_path
    end
  end
end
