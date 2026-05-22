# app/controllers/sessions_controller.rb
class SessionsController < ApplicationController
  allow_unauthenticated_access only: %i[ new create ]
  rate_limit to: 10, within: 3.minutes, only: :create, with: -> { redirect_to new_session_path, alert: "Muitas tentativas. Tente mais tarde." }

  def new
  end

  def create
    if user = User.authenticate_by(params.permit(:email, :password))
      @session = user.sessions.create!(ip_address: request.remote_ip, user_agent: request.user_agent)
      cookies.signed.permanent[:session_id] = { value: @session.id, httponly: true, secure: Rails.env.production? }
      if user.admin?
        redirect_to admin_dashboard_path, notice: "Bem-vindo de volta, #{user.email}!"
      elsif user.employee?
            redirect_to staff_root_path, notice: "Bom trabalho hoje, #{user.email.split('@').first}!"
      else
        redirect_to portal_root_path, notice: "Bem-vindo ao seu portal!, #{user.email}!"
      end
    else
      flash.now[:alert] = "E-mail ou senha inválidos."
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    Current.session.destroy
    cookies.delete(:session_id)
    redirect_to root_path, notice: "Sessão encerrada."
  end
end