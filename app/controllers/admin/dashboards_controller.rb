# app/controllers/admin/dashboards_controller.rb
module Admin
  class DashboardsController < Admin::BaseController

    def show
      @user = Current.user
      
      case @user.role
      when 'admin'
        render_admin_dashboard
      when 'employee'
        render_employee_dashboard
      else
        root_path
      end
    end

    private

    def render_admin_dashboard
      @date = params[:month] ? Date.parse("#{params[:month]}-01") : Time.zone.today
      @total_users = User.count
      @total_pets = Pet.count
      @total_appointments = Appointment.count
      @appointments_today = Appointment.includes(:customer, :pet, :service).where(starts_at: Time.zone.now.all_day).order(:created_at)
      @low_stock_products = Product.active.low_stock.limit(5)
      @recent_sales = Sale.recent.includes(:user).limit(10)
      @pending_sales = Sale.pending.includes(:customer).order(created_at: :desc)
      @sales_today = Sale.paid.where(created_at: Time.zone.now.all_day).count
      @sales_today_value = Sale.paid.where(created_at: Time.zone.now.all_day).sum(:total_amount)
      transactions = FinancialTransaction.of_month(@date)
      @monthly_revenue = transactions.incomes.sum(:amount)
      @new_customers_month = Customer.of_month(@date).count
      
      @top_services = Appointment.where(status: :completed)
                                .joins(:service)
                                .group("services.name")
                                .count
                                .sort_by { |_name, count| -count }.first(5)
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

  end
end
