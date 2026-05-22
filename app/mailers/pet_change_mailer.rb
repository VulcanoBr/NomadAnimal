# app/mailers/pet_change_mailer.rb
class PetChangeMailer < ApplicationMailer
  def request_processed(change_request)
    @change_request = change_request
    @customer = change_request.customer
    @pet = change_request.pet

    mail(to: @customer.email, subject: "NexoraPet: Atualização da sua solicitação (#{@pet.name})")
  end
end