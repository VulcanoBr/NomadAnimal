module Admin
  class ReportsController < BaseController
    before_action :require_admin

    def index
      @date = params[:month] ? Date.parse("#{params[:month]}-01") : Date.today
      
      transactions = FinancialTransaction.of_month(@date)
      
      @total_income = transactions.incomes.sum(:amount)
      @total_expense = transactions.expenses.sum(:amount)
      @net_profit = @total_income - @total_expense

      # Dados para Módulo 11 (Performance)
      @top_services = Appointment.where(status: :completed, starts_at: @date.all_month)
                                .joins(:service)
                                .group("services.name")
                                .count
                                .sort_by { |_name, count| -count }.first(5)

      @top_products = SaleItem.where(itemable_type: 'Product', created_at: @date.all_month)
                              .joins("INNER JOIN products ON products.id = sale_items.itemable_id")
                              .group("products.name")
                              .sum(:quantity)
                              .sort_by { |_name, qty| -qty }.first(5)
    end
  end
end