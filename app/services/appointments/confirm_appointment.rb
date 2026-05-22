module Appointments
  class ConfirmAppointment
    def initialize(appointment:, confirmed_by: nil)
      @appointment = appointment
      @confirmed_by = confirmed_by
    end

    def call
      return false unless @appointment.scheduled?

      ActiveRecord::Base.transaction do
        sale = create_sale!
        confirm_appointment!(sale)
      end

      true
    rescue ActiveRecord::RecordInvalid => e
      Rails.logger.error("ConfirmAppointment ERROR: #{e.record.errors.full_messages}")
      false
    end

    private

    attr_reader :appointment, :confirmed_by

    def create_sale!
      return appointment.sale if appointment.sale.present?

      Sale.create!(
        appointment: appointment,
        customer: appointment.customer,
        user: confirmed_by || appointment.employee,
        status: :pending,
        total_amount: appointment.service.price,
        sale_items_attributes: [
          {
            itemable: appointment.service,
            quantity: 1,
            unit_price: appointment.service.price
          }
        ]
      )
    end

    def confirm_appointment!(sale)
      appointment.update!(
        status: :confirmed,
        sale: sale
      )
    end
  end
end
