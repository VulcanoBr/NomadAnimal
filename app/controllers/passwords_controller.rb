# app/controllers/passwords_controller.rb
class PasswordsController < ApplicationController
  allow_unauthenticated_access
  before_action :set_user_by_token, only: %i[ edit update ]

  def new
    # View de "Esqueci minha senha"
  end

  def create
    if user = User.find_by(email: params[:email])
      PasswordsMailer.reset(user).deliver_later
    end
    
    # Por segurança, sempre redirecionamos com a mesma mensagem para evitar descoberta de e-mails
    redirect_to new_session_path, notice: "Se o e-mail existir em nossa base, você receberá um link de recuperação em instantes."
  end

  def edit
    # View de "Digitar nova senha"
  end

  def update
    if @user.update(params.permit(:password, :password_confirmation))
      redirect_to new_session_path, notice: "Senha redefinida com sucesso. Faça login agora."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def set_user_by_token
    # O método find_by_token_for é nativo do Rails 8
    @user = User.find_by_token_for(:password_reset, params[:token])
    
    unless @user
      redirect_to new_password_path, alert: "O link de recuperação é inválido ou expirou."
    end
  end
end