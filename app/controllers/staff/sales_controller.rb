# app/controllers/admin/sales_controller.rb
module Staff
  class SalesController < BaseController
    
    before_action :set_sale, only: [:show, :confirm_payment, :cancel]

    def index
      authorize Sale
      @status = params[:status] || 'paid'
      # Usar policy_scope para garantir que o funcionário veja apenas o que pode (se policy exigir)
      # Mas vamos manter o filtro explícito para seguir a regra de negócio do staff ver SUAS vendas ou todas dependendo da regra
      # No policy scope definimos: user.id se employee.
      @sales = policy_scope(Sale).includes(:customer, :user, :appointment)
                   .where(status: @status)
                   .order(created_at: :desc).page(params[:page]).per(10)
    end

    def show
      # Authorized via set_sale
      @sale_items = @sale.sale_items.includes(:itemable)
    end

    def new
      authorize Sale
      @sale = Sale.new
      @sale.sale_items.build # Começa com uma linha vazia
    end

    def create
      authorize Sale
      begin
        @sale = SaleService.create_direct_sale(
          sale_params: sale_params,
          user: Current.user,
          payment_method: params[:payment_method] || :cash
        )
        redirect_to staff_sale_path(@sale), notice: "Venda realizada com sucesso!"
      rescue SaleService::SaleError => e
        @sale = Sale.new(sale_params)
        flash.now[:alert] = e.message
        render :new, status: :unprocessable_entity
      end
    end

    def confirm_payment
      authorize @sale, :confirm_payment?
      if @sale.pending?
        begin
          SaleService.confirm_payment!(
            sale: @sale,
            user: Current.user,
            payment_method: params[:payment_method] || :pix
          )
          redirect_to admin_sale_path(@sale), notice: "Pagamento confirmado!"
        rescue SaleService::SaleError => e
          redirect_to admin_sale_path(@sale), alert: e.message
        end
      end
    end

    def cancel
      authorize @sale, :cancel?
      begin
        SaleService.void!(sale: @sale, user: Current.user, reason: "Cancelado pelo Administrador")
        redirect_to admin_sales_path, notice: "Venda cancelada e itens devolvidos ao estoque."
      rescue SaleService::SaleError => e
        redirect_to admin_sales_path, alert: e.message
      end
    end

    private

    def current_user
      Current.user
    end

    def set_sale
      @sale = Sale.find(params[:id])
      authorize @sale
    end

    def sale_params
      params.require(:sale).permit(:customer_id, :discount_amount, 
        sale_items_attributes: [:id, :itemable_id, :itemable_type, :quantity, :unit_price, :_destroy])
    end
    
  end
end