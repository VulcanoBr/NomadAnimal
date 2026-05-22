# app/controllers/appointments_controller.rb
class AppointmentsController < ApplicationController
  def index
    @date = params[:date] ? Date.parse(params[:date]) : Date.today
    @appointments = Appointment.includes(:customer, :pet, :service, :employee)
                               .for_day(@date)
                               .order(starts_at: :asc)
    @employees = if params[:service_id]
               Service.find(params[:service_id]).qualified_professionals
             else
               User.where(role: [:admin, :employee])
             end
  end

  def available_slots
    date = Date.parse(params[:date])
    service = Service.find(params[:service_id])
    pet     = Pet.find(params[:pet_id])  # current_customer.pets.find(params[:pet_id])

    slots = AppointmentSlotsService.call(
      date: date,
      service: service,
      pet: pet

    )

    render json: slots
  rescue ArgumentError, ActiveRecord::RecordNotFound => e
    Rails.logger.error(e.message)
    render json: [], status: :unprocessable_entity
  end

  def new
    @appointment = Appointment.new(starts_at: params[:starts_at])
    @customers = Customer.active.order(:name)
    @services = Service.where(active: true).order(:name)
    @employees = User.where(role: [:admin, :employee])
  end


  def create
    @appointment = Appointment.new(appointment_params)
    
    if @appointment.save
      AppointmentNotificationJob.perform_later(@appointment)
      redirect_to appointments_path(date: @appointment.starts_at.to_date), notice: "Agendamento criado! O cliente receberá um e-mail de confirmação."
    else
      @customers = Customer.active
      @services = Service.where(active: true)
      @employees = User.where(role: [:admin, :employee])
      render :new, status: :unprocessable_entity
    end
  end

  def update_status
    @appointment = Appointment.find(params[:id])
    if @appointment.update(status: params[:status])
      redirect_back fallback_location: appointments_path, notice: "Status atualizado para #{@appointment.status.humanize}"
    end
  end

  def checkout
    @appointment = Appointment.find(params[:id])
    
    # Cria uma venda pré-preenchida com o serviço do agendamento
    @sale = Sale.new(
      customer: @appointment.customer,
      appointment: @appointment,
      user: Current.user
    )
    @sale.sale_items.build(
      itemable: @appointment.service,
      quantity: 1,
      unit_price: @appointment.total_price
    )
    # Aqui renderizamos a mesma view de 'new' de sales, mas já povoada
    @products = Product.where("stock_quantity > 0")
    render "sales/new"
  end

  private

  def appointment_params
    params.require(:appointment).permit(:customer_id, :pet_id, :service_id, :employee_id, 
                  :starts_at, :status)
  end
end