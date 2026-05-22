# app/controllers/portal/dashboards_controller.rb
module Portal
  class DashboardsController < BaseController
    def show
      @pets = current_customer.pets
      @upcoming_appointments = current_customer.appointments.upcoming.limit(3)
      @recent_orders = current_customer.sales.order(created_at: :desc).limit(5)
    end
  end
end