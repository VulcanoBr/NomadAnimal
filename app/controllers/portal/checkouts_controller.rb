# app/controllers/portal/checkouts_controller.rb
module Portal
  class CheckoutsController < BaseController
    def create
      authorize Sale, :create?
      if session[:cart].blank?
        return redirect_to portal_products_path, alert: "Seu carrinho está vazio."
      end

      begin
        @sale = SaleService.create_from_cart(
          customer: current_customer,
          cart: session[:cart],
          user: nil # Service handles default admin assignment
        )

        session[:cart] = nil # Limpa o carrinho
        redirect_to portal_order_path(@sale), notice: "Pedido realizado! Realize o PIX para confirmar."
      rescue SaleService::SaleError => e
        redirect_to portal_cart_path, alert: "Erro ao processar pedido: #{e.message}"
      end
    end
  end
end