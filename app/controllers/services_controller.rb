# app/controllers/services_controller.rb
class ServicesController < ApplicationController
  def index
    @services = Service.all
  end

  def create
    @service = Service.new(service_params)
    if @service.save
      redirect_to services_path, notice: "Serviço cadastrado!"
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def service_params
    params.require(:service).permit(:name, :description, :price, :duration_minutes, :active)
  end
end