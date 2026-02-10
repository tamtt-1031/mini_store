Rails.application.routes.draw do
  # Admin Authentication
  devise_for :admin_users, path: 'admin', controllers: {
    sessions: 'admin_users/sessions'
  }
  
  # Admin Area
  namespace :admin do
    root 'dashboard#index'
    
    resources :products do
      member do
        patch :toggle_publish
      end
    end
    
    resources :categories
    
    resources :orders, only: [:index, :show, :update] do
      member do
        patch :update_status
      end
    end
    
    resources :inventory, only: [:index] do
      member do
        patch :adjust
      end
    end
  end
  
  # Customer Area
  root 'home#index'
  
  resources :products, only: [:index, :show]
  resources :categories, only: [:show], param: :slug
  
  resource :cart, only: [:show, :destroy] do
    post :add_item
    patch :update_item
    delete :remove_item
  end
  
  resources :orders, only: [:new, :create] do
    member do
      get :confirmation
    end
  end
  
  # For details on the DSL available within this file, see https://guides.rubyonrails.org/routing.html
end
