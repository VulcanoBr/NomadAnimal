module Admin
  class CategoriesController < BaseController
    
    before_action :set_category, only: [:show, :edit, :update, :destroy, :toggle_active]

    # GET /admin/product_categories
    def index
      @categories = Category.order(:name)
    end

    # GET /admin/categories/:id
    def show
      @products = Product.where(category_id: params[:id] ).page(params[:page]).per(10)
    end

    # GET /admin/categories/new
    def new
      @category = Category.new
    end

    # GET /admin/categories/:id/edit
    def edit
    end

    # POST /admin/categories
    def create
      @category = category_params

      if @category.save
        
        flash[:success] = "Categoria criada com sucesso!"
        redirect_to admin_categories_path
      else
        flash.now[:alert] = "Não foi possível criar a categoria."
        render :new, status: :unprocessable_entity
      end
    end

    # PATCH /admin/categories/:id
    def update
      if @category.update(category_params)
        
        flash[:success] = "Categoria atualizada com sucesso!"
        redirect_to admin_categories_path
      else
        flash.now[:alert] = "Não foi possível atualizar a categoria."
        render :edit, status: :unprocessable_entity
      end
    end

    # DELETE /admin/categories/:id
    def destroy
      if @category.products.any?
        flash[:alert] = "Não é possível excluir uma categoria com produtos associados."
      elsif @category.update(active: false)
        
        flash[:success] = "Categoria desativada com sucesso!"
      else
        flash[:alert] = "Não foi possível desativar a categoria."
      end
      redirect_to admin_categories_path
    end

    # PATCH /admin/categories/:id/toggle_active
    def toggle_active
      new_status = !@category.active?
      
      if @category.update(active: new_status)
        flash[:success] = "Categoria #{new_status ? 'ativada' : 'desativada'} com sucesso!"
      else
        flash[:alert] = "Não foi possível alterar o status da categoria."
      end
      redirect_back(fallback_location: admin_categories_path)
    end

    private

    def set_category
      @category = Category.find(params[:id])
    end

    def category_params
      params.require(:category).permit(:name, :description, :active)
    end
  end
end