# app/controllers/portal/pets_controller.rb
module Portal
  class PetsController < BaseController
    def index
      # O escopo garante que o cliente NUNCA veja pets de outros clientes
      @pets = current_customer.pets.order(:name)
    end

    def show
      # Usar current_customer.pets.find garante segurança (404 se o ID for de outro cliente)
      @pet = current_customer.pets.find(params[:id])
      @medical_records = @pet.medical_records.order(date: :desc)
    end

    def new
      @pet = current_customer.pets.new
    end

    def create
      @pet = current_customer.pets.new(pet_params)
      
      if @pet.save
        redirect_to portal_pet_path(@pet), notice: "🐾 #{@pet.name} foi cadastrado com sucesso! Agora você já pode agendar serviços."
      else
        render :new, status: :unprocessable_entity
      end
    end

    private

    def pet_params
      params.require(:pet).permit(:name, :species, :breed, :birth_date, :weight, :gender, :photo, :observations)
    end

  end
end