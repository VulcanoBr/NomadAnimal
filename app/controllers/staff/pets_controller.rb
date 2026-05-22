# app/controllers/staff/pets_controller.rb
module Staff
  class PetsController < BaseController
    def index
      @query = params[:query]
      @pets = if @query.present?
                Pet.where("name ILIKE ?", "%#{@query}%").order(:name)
              else
                Pet.none # Inicia vazio para forçar a busca
              end
    end

    def show
      @pet = Pet.find(params[:id])
      @medical_records = @pet.medical_records.includes(:user).order(date: :desc)
    end
  end
end