# app/controllers/products_controller.rb
class ProductsController < ApplicationController
  def index
    @products = Product.where(active: true).where("stock_quantity > 0").order(:name)
    @low_stock_count = Product.low_stock.count
  end

  def update_stock
    @product = Product.find(params[:id])
    if @product.increment!(:stock_quantity, params[:quantity].to_i)
      redirect_to products_path, notice: "Estoque atualizado!"
    end
  end

  private

  def product_params
    params.require(:product).permit(:name, :price, :stock_quantity, :min_stock_level, :category_id, :sku)
  end
end