# app/controllers/concerns/authenticate.rb
module Authenticate
  extend ActiveSupport::Concern

  included do
    before_action :set_current_session
    before_action :require_authentication
    helper_method :authenticated?
  end

  class_methods do
    def allow_unauthenticated_access(**options)
      skip_before_action :require_authentication, **options
    end
  end

  private

  def authenticated?
    Current.session.present?
  end

  # Apenas tenta encontrar a sessão se o cookie existir
  def set_current_session
    if session_record = find_session_by_cookie
      Current.session = session_record
    end
  end

  # Bloqueia o acesso se não houver sessão
  def require_authentication
    unless authenticated?
      request_authentication
    end
  end

  def find_session_by_cookie
    # O uso de .user garante que a sessão só é válida se o usuário existir
    Session.find_by(id: cookies.signed[:session_id])&.tap do |session|
      Current.session = session
    end
  end

  def request_authentication
    session[:return_to_after_authenticating] = request.url
    redirect_to new_session_path, alert: "Você precisa entrar para acessar esta página."
  end

  def after_authentication_url
    session.delete(:return_to_after_authenticating) || root_url
  end
end