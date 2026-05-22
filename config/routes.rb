Rails.application.routes.draw do
  get "home/index"
  # Autenticação Rails 8
  resource :session, only: [ :new, :create, :destroy ]
  resources :passwords, param: :token, only: [:new, :create, :edit, :update]

  get  "signup", to: "registrations#new"
  post "signup", to: "registrations#create"

  root "home#index"

  get "products", to: "home#products", as: :products
  get "services", to: "home#services", as: :services
  get "about", to: "home#about", as: :about
  get "contact", to: "home#contact", as: :contact
  post "contact", to: "home#send_contact", as: :send_contact

  namespace :admin do
    resource :dashboard, only: [:show]
    resources :reports, only: [:index]
    resources :users
    resources :categories do
      member do
        patch :toggle_active
      end
    end
    resources :products do
      member do
        patch :toggle_active
        post :adjust_stock    # ← Ajuste de estoque
      end
      collection do
        get :low_stock        # ← Produtos com estoque baixo
        get :out_of_stock     # ← Produtos esgotados
      end
    end
    resources :customers do
      resources :pets, only: [:new, :create, :index, :show]
    end
    resources :pets do
      resources :medical_records, only: [:create] 
    end
    resources :appointments do
      member do
        patch :update_status
      end
    end
    resources :sales do
      member do
        patch :confirm_payment
        patch :cancel
      end
    end
    
    resources :services
    resources :pet_change_requests, only: [:index, :show] do
      member do
        patch :approve
        patch :reject
      end
    end
  end

  namespace :staff do
    root to: "dashboards#show"
    resources :appointments, only: [:index, :show, :new, :create] do
      member do
        patch :start_service    # Mudar status para 'in_progress'
        patch :complete_service # Mudar status para 'completed'
      end
    end
    resources :pets, only: [:index, :show] do
      resources :medical_records, only: [:create] # Vets precisam registrar consultas
    end
    resources :customers, only: [:index, :show]
    resources :sales
  end

  namespace :portal do
    root to: "dashboards#show"
    resources :pets, only: [:index, :new, :create, :show]
    resources :appointments, only: [:index, :new, :create, :show]
    resources :orders, only: [:index, :show] # Histórico de compras/vendas
    resources :pet_change_requests, only: [:new, :create]
    resources :products, only: [:index, :show] # Vitrine
    get    "cart",            to: "carts#show",        as: :cart
    post   "cart/add_item",   to: "carts#add_item",    as: :add_item_cart
    delete "cart/remove_item",to: "carts#remove_item", as: :remove_item_cart
    delete "cart",            to: "carts#destroy",     as: :destroy_cart
    resources :checkouts, only: [:create] # Finalização
    resource :profile, only: [:edit, :update]
    resource :security, only: [:edit, :update]
  end

  resources :customers do
    get :pets, on: :member 
    resources :pets
  end

  resources :appointments do
    member do
      patch :update_status
    end
    collection do
      get :available_slots
    end
  end

  resources :users
  resources :pets do
    resources :medical_records, only: [:create] 
  end
  resources :products
  resources :services
  resources :sales, only: [:index, :new, :create, :show]
  resources :financial_transactions, only: [:index]
end