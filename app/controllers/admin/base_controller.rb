
module Admin
  class BaseController < ApplicationController
    before_action { authorize :admin_access, :access? }
    before_action :set_admin_sidebar_counts
    
    layout "admin"

    private

    def set_admin_sidebar_counts
      # Como este controller herda do Admin::Base, estas variáveis 
      # SEMPRE existirão para o layout admin.html.erb
      @pending_sales_count = Sale.pending.count
      @today_appointments_count = Appointment.where(starts_at: Time.zone.now.all_day).count
    end
  end
end