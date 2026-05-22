# app/controllers/registrations_controller.rb
class RegistrationsController < ApplicationController
  allow_unauthenticated_access
  
  def new
    @customer = Customer.new
  end

  def create
    @customer = Customer.new(customer_params)
    @user = User.new(
      email: customer_params[:email],
      password: params[:password],
      password_confirmation: params[:password_confirmation],
      role: :customer,
      verified: true
    )

    user_is_valid = @user.valid?
    customer_is_valid = @customer.valid?

    if user_is_valid && customer_is_valid
      ActiveRecord::Base.transaction do
        @user.save!
        @customer.user = @user
        @customer.status = :active
        @customer.save!
        
        # Login automático
        session_record = @user.sessions.create!(
          ip_address: request.remote_ip, 
          user_agent: request.user_agent
        )
        cookies.signed.permanent[:session_id] = { value: session_record.id, httponly: true }
        
        redirect_to portal_root_path, notice: "Bem-vindo ao NexoraPet!"
      end
    else
      # Agora que ambos foram validados, transferimos os erros do User para o Customer
      @user.errors.each do |error|
        # Evita duplicar erro de e-mail se ambos os models reclamarem
        unless @customer.errors.include?(error.attribute) && error.attribute == :email
          @customer.errors.add(error.attribute, error.message)
        end
      end
      
      render :new, status: :unprocessable_entity
    end
  rescue => e
    logger.error "Erro no cadastro: #{e.message}"
    flash.now[:alert] = "Não foi possível completar o cadastro. Verifique os dados."
    render :new, status: :unprocessable_entity
  end

  private

  def customer_params
    params.require(:customer).permit(:name, :email, :cpf, :phone, :zip_code, :street, :number, :complement,
                                      :neighborhood, :city, :state)
  end
end