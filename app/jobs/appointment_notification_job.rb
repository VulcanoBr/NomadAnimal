class AppointmentNotificationJob < ApplicationJob
  queue_as :default

  def perform(appointment)
    # Aqui chamamos o Mailer criado anteriormente
    AppointmentMailer.confirmation_email(appointment).deliver_now
  end
end