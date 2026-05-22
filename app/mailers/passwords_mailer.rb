# app/mailers/passwords_mailer.rb
class PasswordsMailer < ApplicationMailer
  def reset(user)
    @user = user
    # Gera o token específico definido no model
    @token = user.generate_token_for(:password_reset)
    
    mail to: user.email, subject: "NomadAnimal: Recuperação de Senha"
  end
end