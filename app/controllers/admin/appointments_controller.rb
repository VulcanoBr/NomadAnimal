# app/controllers/admin/appointments_controller.rb
module Admin
  class AppointmentsController < BaseController
    before_action :require_admin
    before_action :set_appointment, only: [:show, :edit, :update, :destroy, :update_status]

    def index
      @date = params[:date] ? Date.parse(params[:date]) : Date.today
      
      # Agendamentos do dia selecionado
      @appointments_today = Appointment.includes(:customer, :pet, :service, :employee)
                                       .for_day(@date)
                                       .order(starts_at: :asc)

      # Agendamentos Futuros (a partir do fim do dia selecionado)
      # Limitamos em 20 para não sobrecarregar a página, mas você pode ajustar
      @upcoming_appointments = Appointment.includes(:customer, :pet, :service, :employee)
                                          .where("starts_at > ?", @date.end_of_day)
                                          .where.not(status: :cancelled)
                                          .order(starts_at: :asc)
                                          .limit(20)
    end


    def show
    end

    def new
      @appointment = Appointment.new
      @customers = Customer.active.order(:name)
      @services = Service.where(active: true).order(:name)
    end

    def edit
      @customers = Customer.active.order(:name)
      @services = Service.where(active: true).order(:name)
      # Aqui entra a inteligência: só mostra funcionários que sabem fazer este serviço
      @qualified_employees = @appointment.service.qualified_professionals
    end

    def create
      @appointment = Appointment.new(appointment_params)
      if @appointment.save
        redirect_to admin_appointment_path(@appointment), notice: "Agendamento criado com sucesso!"
      else
        @customers = Customer.active.order(:name)
        @services = Service.where(active: true).order(:name)
        render :new, status: :unprocessable_entity
      end
    end

    def update
      if @appointment.update(appointment_params)
        redirect_to admin_appointments_path(date: @appointment.starts_at.to_date), notice: "Agendamento atualizado!"
      else
        @customers = Customer.active.order(:name)
        @services = Service.where(active: true).order(:name)
        render :edit, status: :unprocessable_entity
      end
    end

    def update_status
      result =
        case params[:status]
        when "confirmed"
          Appointments::ConfirmAppointment.new(
            appointment: @appointment,
            confirmed_by: Current.user
          ).call

        when "in_progress"
          @appointment.confirmed? &&
            @appointment.update(status: :in_progress)

        when "completed"
          Appointments::CompleteAppointment.new(
            appointment: @appointment,
            completed_by: Current.user
          ).call

        when "cancelled"
          Appointments::CancelAppointment.new(
            appointment: @appointment,
            cancelled_by: Current.user
          ).call

        else
          false
        end

      if result
        redirect_to admin_appointments_path, notice: "Status atualizado com sucesso."
      else
        redirect_back fallback_location: admin_appointments_path,
                      alert: "Não foi possível atualizar o status."
      end
    end

    def destroy
      @appointment.destroy
      redirect_to admin_appointments_path, notice: "Agendamento removido."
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
      @appointment = Appointment.find(params[:id])
    end

    def appointment_params
      params.require(:appointment).permit(:customer_id, :pet_id, :service_id, :employee_id, :starts_at, :status)
    end
  end
end