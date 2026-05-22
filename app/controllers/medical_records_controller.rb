# app/controllers/medical_records_controller.rb
class MedicalRecordsController < ApplicationController
  before_action :set_pet

  def create
    # Busca o pet pelo ID da URL (ex: /pets/3/medical_records)
    @pet = Pet.find(params[:pet_id])
    @medical_record = @pet.medical_records.new(medical_record_params)
    @medical_record.user = Current.user # O admin/funcionário logado

    if @medical_record.save
      # Redireciona de volta para a ficha do pet no Admin ou Staff dependendo de quem salvou
      path = Current.user.employee? ? staff_pet_path(@pet) : admin_pet_path(@pet)
      redirect_to path, notice: "Registro médico adicionado com sucesso!"
    else
      redirect_back fallback_location: root_path, alert: "Erro ao salvar: " + @medical_record.errors.full_messages.to_sentence
    end
  end

  private

  def set_pet
    @pet = Pet.find(params[:pet_id])
  end

  def medical_record_params
    params.require(:medical_record).permit(:title, :description, :category, :date)
  end
end