# app/controllers/portal/pet_change_requests_controller.rb
module Portal
  class PetChangeRequestsController < BaseController
    before_action :set_pet

    def new
      @change_request = @pet.pet_change_requests.new(request_type: params[:type] || :data_update)
    end

    def create
      @change_request = @pet.pet_change_requests.new(
        customer: current_customer,
        request_type: params[:pet_change_request][:request_type]
      )

      # Se for uma atualização de dados, filtramos e salvamos o que foi enviado
      if @change_request.data_update? && params[:pet].present?
        # Capturamos apenas as mudanças enviadas no formulário
        @change_request.proposed_changes = params[:pet].to_unsafe_h.slice(*PetChangeRequest::ALLOWED_FIELDS)
      end

      if @change_request.save
        redirect_to portal_pet_path(@pet), notice: "Sua solicitação foi enviada e está em análise pela nossa equipe."
      else
        render :new, status: :unprocessable_entity
      end
    end

    private

    def set_pet
      @pet = current_customer.pets.find(params[:pet_id])
    end
  end
end