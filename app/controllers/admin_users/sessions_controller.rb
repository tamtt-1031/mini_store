module AdminUsers
  class SessionsController < Devise::SessionsController
    layout 'admin_auth'

    # Override Devise to redirect to admin dashboard after login
    def after_sign_in_path_for(_resource)
      admin_root_path
    end

    # Override Devise to redirect to home after logout
    def after_sign_out_path_for(_resource_or_scope)
      root_path
    end
  end
end
