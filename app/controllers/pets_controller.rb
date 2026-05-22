# app/controllers/pets_controller.rb
class PetsController < ApplicationController
  def index
    @pets = Pet.includes(:customer).order(:name)
  end

  def new
    @pet = Pet.new
    @customers = Customer.active # Para o select no form
  end

  def create
    @pet = Pet.new(pet_params)
    if @pet.save
      redirect_to @pet, notice: "Pet cadastrado com sucesso!"
    else
      @customers = Customer.active
      render :new, status: :unprocessable_entity
    end
  end

  private

  def pet_params
    params.require(:pet).permit(:name, :species, :breed, :birth_date, :weight, :gender, :customer_id, :photo, :observations)
  end
end