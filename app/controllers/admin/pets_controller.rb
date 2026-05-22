# app/controllers/admin/pets_controller.rb
module Admin
  class PetsController < BaseController
    before_action :require_admin
    before_action :set_pet, only: %i[ show edit update destroy ]

    def index
      @query = params[:query]
      @pets = if @query.present?
                Pet.joins(:customer)
                  .where("pets.name ILIKE :q OR customers.name ILIKE :q", q: "%#{@query}%").page(params[:page]).per(10)
              else
                Pet.includes(:customer).all.order(created_at: :desc).page(params[:page]).per(10)
              end
      
    end

    def show
      @medical_records = @pet.medical_records.includes(:user).order(date: :desc)
    end

    def new
      @pet = Pet.new
      @customers = Customer.active # Para selecionar o dono no formulário
    end

    def edit
      @customers = Customer.active
    end

    def create
      @pet = Pet.new(pet_params)

      if @pet.save
        redirect_to admin_pet_path(@pet), notice: "Pet cadastrado com sucesso!"
      else
        @customers = Customer.active
        render :new, status: :unprocessable_entity
      end
    end

    def update
      if @pet.update(pet_params)
        redirect_to admin_pet_path(@pet), notice: "Dados do pet atualizados com sucesso."
      else
        @customers = Customer.active
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      @pet.destroy
      redirect_to admin_pets_path, notice: "Registro do pet removido do sistema."
    end

    private

    def set_pet
      @pet = Pet.find(params[:id])
    end

    def pet_params
      params.require(:pet).permit(:customer_id, :name, :species, :breed, :birth_date, :weight, :gender, :photo, :observations)
    end
  end
end