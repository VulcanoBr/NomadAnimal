# app/controllers/portal/base_controller.rb
module Portal
  class BaseController < ApplicationController
    before_action { authorize :portal_access, :access? }
    layout "portal" # Layout diferente, mais amigável para o cliente

    private

    # Helper para facilitar a busca de dados do próprio cliente
    def current_customer
      @current_customer ||= Current.user.customer
    end
    helper_method :current_customer
  end
end