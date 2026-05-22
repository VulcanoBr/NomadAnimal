# app/controllers/stock_movements_controller.rb
class StockMovementsController < ApplicationController
  def index
    @product = Product.find(params[:product_id])
    @movements = @product.stock_movements.order(created_at: :desc)
  end

  def create
    @product = Product.find(params[:product_id])
    quantity = params[:quantity].to_i
    
    # Se for perda ou ajuste negativo, garantimos que o número enviado seja negativo
    quantity = -quantity.abs if %w[loss manual_adjustment].include?(params[:movement_type]) && quantity > 0

    if @product.update_stock!(quantity, params[:movement_type], Current.user, params[:note])
      redirect_to product_stock_movements_path(@product), notice: "Estoque atualizado com sucesso!"
    else
      redirect_to product_stock_movements_path(@product), alert: "Erro ao atualizar estoque."
    end
  end
end