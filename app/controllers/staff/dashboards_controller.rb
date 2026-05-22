# app/controllers/staff/dashboards_controller.rb
module Staff
  class DashboardsController < BaseController
    def show
      # Agendamentos do dia vinculados especificamente a este funcionário
      @my_appointments = Appointment.includes(:employee)
                                     .where(employee_id: current_user, starts_at: Time.zone.now.all_day)
                                     .order(starts_at: :asc)
      
      # Estatísticas rápidas do dia
      @pending_count = @my_appointments.where(status: [:scheduled, :confirmed]).count
      @completed_count = @my_appointments.where(status: :completed).count

      @date = params[:date] ? Date.parse(params[:date]) : Date.today
      @upcoming_appointments = Appointment.includes(:customer, :pet, :service, :employee)
                                          .where(employee_id: current_user)
                                          .where("starts_at > ?", @date.end_of_day)
                                          .where.not(status: :cancelled)
                                          .order(starts_at: :asc)
                                          .limit(10)
    
    end
    
    private
    def current_user
      Current.user
    end
  end
end