# app/controllers/admin/pet_change_requests_controller.rb
class Admin::PetChangeRequestsController < BaseController
  before_action :require_admin

  def index
    @requests = PetChangeRequest.pending.includes(:pet, :customer)
  end

  def approve
    @request = PetChangeRequest.find(params[:id])
    if @request.apply_changes!(Current.user)
      # Envia e-mail em background (Rails 8 Solid Queue)
      PetChangeMailer.request_processed(@request).deliver_later
      redirect_to admin_pet_change_requests_path, notice: "Solicitação aprovada e e-mail enviado ao tutor."
    end
  end
end