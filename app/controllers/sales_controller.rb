# app/controllers/sales_controller.rb
class SalesController < ApplicationController

  def new
    authorize Sale
    @sale = Sale.new
    @sale.sale_items.build # Inicia com um item vazio
    @products = Product.where("stock_quantity > 0")
    @services = Service.where(active: true)
  end

  def create
    authorize Sale
    begin
      @sale = SaleService.create_direct_sale(
        sale_params: sale_params,
        user: Current.user,
        payment_method: params[:payment_method] || :cash
      )
      redirect_to @sale, notice: "Venda realizada com sucesso!"
    rescue SaleService::SaleError => e
      @sale = Sale.new(sale_params)
      flash.now[:alert] = e.message
      render :new, status: :unprocessable_entity
    end
  end

  def show
    @sale = Sale.find(params[:id])
    authorize @sale
  end

  private


  def sale_params
    params.require(:sale).permit(:customer_id, :total_amount, :discount_amount, 
                                sale_items_attributes: [:id, :itemable_type, :itemable_id, :quantity, :unit_price, :_destroy])
  end
  
end