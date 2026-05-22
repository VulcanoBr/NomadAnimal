# app/controllers/portal/appointments_controller.rb
module Portal
  class AppointmentsController < BaseController
    def index
      @upcoming_appointments = current_customer.appointments
                                               .includes(:pet, :service)
                                               .where("starts_at >= ?", Time.current)
                                               .order(starts_at: :asc)

      @past_appointments = current_customer.appointments
                                           .includes(:pet, :service)
                                           .where("starts_at < ?", Time.current)
                                           .order(starts_at: :desc)

    end

    def show
      @appointment = current_customer.appointments.find(params[:id])
    end

    def new
      @appointment = current_customer.appointments.new
      # O cliente só pode escolher entre os SEUS pets
      @my_pets = current_customer.pets
      @services = Service.where(active: true)
    end

    

    def create
      @appointment = current_customer.appointments.new(appointment_params)
      
      # Forçamos o status inicial como 'scheduled' e garantimos que o pet é dele
      @appointment.status = :scheduled
      
      if @appointment.save
        # Módulo 12: Notificação para o Administrador (Solid Queue)
        AppointmentNotificationJob.perform_later(@appointment)
        
        redirect_to portal_appointments_path, notice: "Agendamento realizado! Aguardamos você e seu pet."
      else
        @my_pets = current_customer.pets
        @services = Service.where(active: true)
        render :new, status: :unprocessable_entity
      end
    end

    private

    def appointment_params
      # Note que NÃO permitimos customer_id aqui por segurança, 
      # ele é injetado via current_customer.appointments.new
      params.require(:appointment).permit(:pet_id, :service_id, :starts_at)
    end
  end
end