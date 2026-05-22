# app/controllers/portal/carts_controller.rb
module Portal
  class CartsController < BaseController
    def show
      # Carrega os produtos que estão na sessão
      @cart_items = []
      @total = 0
      if session[:cart]
        session[:cart].each do |product_id, quantity|
          product = Product.find(product_id)
          subtotal = product.price * quantity
          @cart_items << { product: product, quantity: quantity, subtotal: subtotal }
          @total += subtotal
        end
      end
    end

    def add_item
      product = Product.find(params[:product_id])
      session[:cart] ||= {}
      
      # Verifica estoque
      requested_qty = (session[:cart][product.id.to_s] || 0) + 1
      if product.stock_quantity >= requested_qty
        session[:cart][product.id.to_s] = requested_qty
        redirect_to portal_products_path, notice: "#{product.name} adicionado ao carrinho!"
      else
        redirect_to portal_products_path, alert: "Desculpe, estoque insuficiente."
      end
    end

    def remove_item
      session[:cart].delete(params[:product_id].to_s)
      redirect_to portal_cart_path, notice: "Item removido."
    end

    def destroy
      session[:cart] = nil
      redirect_to portal_products_path, notice: "Carrinho esvaziado."
    end
  end
end