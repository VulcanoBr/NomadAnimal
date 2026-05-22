# app/controllers/portal/products_controller.rb
module Portal
  class ProductsController < BaseController
    def index
      # Busca produtos ativos e com estoque para a vitrine
      @products = Product.where(active: true).where("stock_quantity > 0").order(:name)
    end

    def show
      @product = Product.find(params[:id])
    end
  end
end