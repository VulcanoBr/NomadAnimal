# app/controllers/admin/services_controller.rb
module Admin
  class ServicesController < BaseController
    before_action :require_admin
    before_action :set_service, only: %i[ show edit update destroy ]

    def index
      @services = Service.all.order(:name)
    end

    def show
      # Mostra quais funcionários fazem este serviço (Expertise)
      @qualified_staff = @service.qualified_professionals
    end

    def new
      @service = Service.new
    end

    def edit
    end

    def create
      @service = Service.new(service_params)

      if @service.save
        redirect_to admin_service_path(@service), notice: "Serviço criado com sucesso!"
      else
        render :new, status: :unprocessable_entity
      end
    end

    def update
      if @service.update(service_params)
        redirect_to admin_service_path(@service), notice: "Serviço atualizado com sucesso."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      @service.destroy
      redirect_to admin_services_path, notice: "Serviço removido."
    end

    private

    def set_service
      @service = Service.find(params[:id])
    end

    def service_params
      params.require(:service).permit(:name, :description, :price, :duration_minutes, :active, :service_type )
    end
  end
end