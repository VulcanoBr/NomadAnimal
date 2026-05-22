# app/controllers/application_controller.rb
class ApplicationController < ActionController::Base
  include Pundit::Authorization
  include Authenticate

  # Pundit utiliza current_user para autorização.
  # Delegamos para Current.user (Rails CurrentAttributes).
  def current_user
    Current.user
  end
  helper_method :current_user

  private

  def require_admin
    unless Current.user&.admin?
      redirect_to root_path, alert: "Acesso restrito apenas para administradores."
    end
  end

  def require_employee
    unless Current.user&.admin? || Current.user&.employee?
      redirect_to root_path, alert: "Você não tem permissão para realizar esta ação."
    end
  end
end