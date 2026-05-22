# app/controllers/dashboard_controller.rb
class DashboardController < ApplicationController
  before_action :authenticate_user!

  def index
    @user = current_user
    
    case @user.role.name
    when 'Administrador'
      render_admin_dashboard
    when 'Funcionário'
      render_employee_dashboard
    when 'Cliente'
      render_client_dashboard
    else
      render_default_dashboard
    end
  end

  private

  def render_admin_dashboard
    @total_users = User.count
    @total_pets = Pet.count
    @total_appointments = Appointment.count
    @appointments_today = Appointment.today.includes(:user, :pet, :service).order(:scheduled_at)
    @low_stock_products = Product.active.low_stock.limit(5)
    @recent_sales = Sale.recent.includes(:user).limit(10)
  end

  def render_employee_dashboard
    @my_appointments_today = current_user.professional_appointments
                                         .today
                                         .includes(:user, :pet, :service)
                                         .order(:scheduled_at)
    
    @my_upcoming_appointments = current_user.professional_appointments
                                           .upcoming
                                           .limit(10)
                                           .includes(:user, :pet, :service)
  end

  def render_client_dashboard
    @my_pets = current_user.pets.active.includes(:appointments)
    @my_appointments = current_user.appointments
                                  .upcoming
                                  .includes(:pet, :service, :professional)
                                  .limit(5)
    @recent_appointments = current_user.appointments
                                      .where(status: [:completed, :cancelled])
                                      .order(scheduled_at: :desc)
                                      .includes(:pet, :service)
                                      .limit(5)
  end

  def render_default_dashboard
    # Dashboard padrão caso role não seja reconhecida
  end
end