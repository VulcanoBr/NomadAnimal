module Appointments
  class CancelAppointment
    def initialize(appointment:, cancelled_by:, reason: nil)
      @appointment = appointment
      @cancelled_by = cancelled_by
      @reason = reason
    end

    def call

      return false unless appointment.confirmed? || appointment.scheduled?

      ActiveRecord::Base.transaction do
        handle_sale!
        cancel_appointment!
      end

      true
    rescue ActiveRecord::RecordInvalid => e
      Rails.logger.error("CancelAppointment ERROR: #{e.message}")
      false
    end

    private

    attr_reader :appointment, :cancelled_by, :reason

    # --------------------
    # Appointment
    # --------------------
    def cancel_appointment!
      appointment.update!(
        status: :cancelled,
        # cancelled_at: Time.current,
        # cancelled_by: cancelled_by,
        # cancellation_reason: reason
      )
    end

    # --------------------
    # Sale
    # --------------------
    def handle_sale!
      return unless appointment.sale

      if appointment.sale.paid?
        refund_sale!
      else
        cancel_sale!
      end
    end

    def cancel_sale!
      appointment.sale.update!(
        status: :cancelled,
        # cancelled_at: Time.current,
        # cancelled_by: cancelled_by
      )
    end

    def refund_sale!
      sale = appointment.sale

      sale.update!(
        status: :refunded,
        # refunded_at: Time.current,
        # refunded_by: cancelled_by
      )

      sale.financial_transactions.create!(
        transaction_type: :refund,
        amount: sale.total_amount,
        payment_method: sale.payment_method,
        occurred_at: Time.current,
        description: "Estorno do agendamento ##{appointment.id}",
        user: cancelled_by
      )
    end
  end
end

