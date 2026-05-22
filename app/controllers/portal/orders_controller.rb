# app/controllers/portal/orders_controller.rb
module Portal
  class OrdersController < BaseController
    def index
      # Listamos todas as vendas do cliente, das mais recentes para as mais antigas
      @orders = current_customer.sales.includes(:sale_items).order(created_at: :desc)
    end

    def show
      # Garantimos que o cliente só veja a sua própria nota/venda
      @order = current_customer.sales.find(params[:id])
    end
  end
end