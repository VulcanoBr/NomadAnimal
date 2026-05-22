# app/mailers/contact_mailer.rb
class ContactMailer < ApplicationMailer
  default from: 'contato@nexorapet.com'

  # Email enviado para o admin quando alguém preenche o formulário de contato
  def contact_email(contact_message)
    @contact_message = contact_message
    
    mail(
      to: 'contato@nexorapet.com', # ou ENV['CONTACT_EMAIL']
      subject: "NexoraPet - Nova mensagem de contato: #{contact_message.subject}",
      reply_to: contact_message.email
    )
  end

  # Email de confirmação enviado para quem preencheu o formulário
  def confirmation_email(contact_message)
    @contact_message = contact_message
    
    mail(
      to: contact_message.email,
      subject: "NexoraPet - Recebemos sua mensagem!"
    )
  end
end
