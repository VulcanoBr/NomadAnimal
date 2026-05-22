module Admin
  class ProductsController < BaseController
    
    before_action :set_product, only: [:show, :edit, :update, :destroy, :toggle_active, :adjust_stock]
    before_action :set_categories, only: [:index, :new, :edit, :create, :update]

    def index
      @products = Product.includes(:category)

      # Busca simples
      if params[:q].present?
        @products = @products.where("products.name ILIKE ?", "%#{params[:q]}%")
      end

      # Filtro por status
      case params[:filter]
      when 'active'
        @products = @products.where(active: true)
      when 'inactive'
        @products = @products.where(active: false)
      when 'low_stock'
        @products = @products.low_stock
      when 'out_of_stock'
        @products = @products.out_of_stock
      end

      # Filtro por categoria
      if params[:category_id].present?
        @products = @products.where(category_id: params[:category_id])
      end

      @products = @products.order(created_at: :desc)
                          .page(params[:page])
                          .per(10)
    end


    # GET /admin/products/low_stock
    def low_stock
      authorize Product
      @products = Product.active.low_stock.includes(:category)
      render :index
    end

    # GET /admin/products/out_of_stock
    def out_of_stock
      authorize Product
      @products = Product.active.out_of_stock.includes(:category)
      render :index
    end

    # GET /admin/products/:id
    def show
      # Authorized via set_product
      @recent_sales = SaleItem.where(itemable_type: @product)
                             .includes(sale: :customer)
                             .order(created_at: :desc)
                             .limit(10)
    end

    # GET /admin/products/new
    def new
      authorize Product
      @product = Product.new
    end

    # GET /admin/products/:id/edit
    def edit
      # Authorized via set_product
    end

    # POST /admin/products
    def create
      authorize Product
      @product = Product.new(product_params)

      if @product.save
        
        flash[:success] = "Produto #{@product.name} cadastrado com sucesso!"
        redirect_to admin_product_path(@product)
      else
        flash.now[:alert] = "Não foi possível cadastrar o produto."
        render :new, status: :unprocessable_entity
      end
    end

    # PATCH /admin/products/:id
    def update
      # Authorized via set_product
      if @product.update(product_params)
        
        flash[:success] = "Produto atualizado com sucesso!"
        redirect_to admin_product_path(@product)
      else
        flash.now[:alert] = "Não foi possível atualizar o produto."
        render :edit, status: :unprocessable_entity
      end
    end

    # DELETE /admin/products/:id
    def destroy
      # Authorized via set_product
      if @product.update(active: false)
        
        flash[:success] = "Produto desativado com sucesso!"
      else
        flash[:alert] = "Não foi possível desativar o produto."
      end
      redirect_to admin_products_path
    end

    # PATCH /admin/products/:id/toggle_active
    def toggle_active
      # Authorized via set_product
      new_status = !@product.active?
      
      if @product.update(active: new_status)
        action = new_status ? "activated" : "deactivated"
        
        flash[:success] = "Produto #{new_status ? 'ativado' : 'desativado'} com sucesso!"
      else
        flash[:alert] = "Não foi possível alterar o status do produto."
      end
      redirect_back(fallback_location: admin_products_path)
    end

    # POST /admin/products/:id/adjust_stock
    def adjust_stock
      # Authorized via set_product
      quantity = params[:quantity].to_i
      type = params[:adjustment_type] # 'add' ou 'remove'
      reason = params[:reason]

      delta = type == 'add' ? quantity : -quantity

      begin
        InventoryService.adjust!(
          product: @product,
          quantity: delta,
          type: :manual_adjustment,
          user: Current.user,
          reason: reason
        )
        flash[:success] = "Estoque ajustado com sucesso! Novo estoque: #{@product.stock_quantity}"
      rescue InventoryService::InventoryError => e
        flash[:alert] = e.message
      end
      redirect_back(fallback_location: admin_product_path(@product))
    end

    private

    def set_product
      @product = Product.find(params[:id])
      authorize @product
    end

    def set_categories
      @categories = Category.active.order(:name)
    end

    def product_params
      params.require(:product).permit(
        :category_id,
        :name,
        :brand,
        :description,
        :price,
        :stock_quantity,
        :min_stock_level,
        :sku,
        :active
      )
    end
  end
end