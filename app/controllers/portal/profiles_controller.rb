# app/controllers/portal/profiles_controller.rb
module Portal
  class ProfilesController < BaseController
    def edit
      @customer = current_customer
    end

    def update
      @customer = current_customer
      
      ActiveRecord::Base.transaction do
        if @customer.update(customer_params)
          # Sincroniza o e-mail com o User associado, se houver
          if @customer.user.present? && @customer.email != @customer.user.email
            @customer.user.update!(email: @customer.email)
          end
          redirect_to edit_portal_profile_path, notice: "Seus dados foram atualizados com sucesso!"
        else
          render :edit, status: :unprocessable_entity
        end
      end
    rescue ActiveRecord::RecordInvalid
      render :edit, status: :unprocessable_entity
    end

    private

    def customer_params
      params.require(:customer).permit(
        :name, :phone, :email, :zip_code, :street, :number, 
        :complement, :neighborhood, :city, :state
      )
    end
  end
end