# app/controllers/staff/appointments_controller.rb
module Staff
  class AppointmentsController < BaseController
    before_action :set_appointment, only: [:start_service, :complete_service]

    def new
      @appointment = Appointment.new
      @customers = Customer.active.order(:name)
      @services = Service.where(active: true).order(:name)
      @employees = User.where(role: [:admin, :employee])
    end

    def start_service
      if @appointment.update(status: :in_progress)
        redirect_to staff_root_path, notice: "Serviço iniciado! Bom trabalho com #{@appointment.pet.name}."
      end
    end

    def complete_service
      if @appointment.update(status: :completed)
        redirect_to staff_root_path, notice: "Serviço finalizado com sucesso."
      end
    end

    def create
      @appointment = Appointment.new(appointment_params)
      if @appointment.save
        redirect_to staff_root_path, notice: "Agendamento criado com sucesso!"
      else
        @customers = Customer.active.order(:name)
        @services = Service.where(active: true).order(:name)
        @employees = User.where(role: [:admin, :employee])
        render :new, status: :unprocessable_entity
      end
    end

    def confirm
      appointment = Appointment.find(params[:id])

      service = Appointments::ConfirmAppointment.new(
        appointment: appointment,
        confirmed_by: current_user
      )

      if service.call
        redirect_to appointment_path(appointment), notice: "Agendamento confirmado."
      else
        redirect_to appointment_path(appointment), alert: "Erro ao confirmar."
      end
    end

    def complete
      appointment = Appointment.find(params[:id])

      service = Appointments::CompleteAppointment.new(
        appointment: appointment,
        payment_method: params[:payment_method]
      )

      if service.call
        redirect_to appointment_path(appointment), notice: "Serviço concluído e pago."
      else
        redirect_to appointment_path(appointment), alert: "Erro ao finalizar."
      end
    end


    private

    def set_appointment
      # Garante que o funcionário só altere agendamentos designados a ele
      @appointment = Current.user.appointments.find(params[:id])
    end

    def appointment_params
      params.require(:appointment).permit(:customer_id, :pet_id, :service_id, :employee_id, :starts_at, :status)
    end
  end
end