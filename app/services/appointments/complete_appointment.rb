module Appointments
  class CompleteAppointment
    def initialize(appointment:, completed_by: nil)
      @appointment = appointment
      @completed_by = completed_by
    end

    def call
      return false unless appointment.confirmed? || appointment.in_progress?

      ActiveRecord::Base.transaction do
        complete_sale!
        complete_appointment!
      end

      true
    rescue ActiveRecord::RecordInvalid => e
      Rails.logger.error(e.message)
      false
    end

    private

    attr_reader :appointment, :completed_by

    def sale
      @sale ||= appointment.sale
    end

    def complete_sale!
      raise ActiveRecord::RecordNotFound, "Sale missing" unless sale

      sale.update!(
        status: :paid,
        updated_at: Time.current
      )
    end

    def complete_appointment!
      appointment.update!(
        status: :completed,
        updated_at: Time.current
        # completed_at: Time.current,
        # completed_by: completed_by
      )
    end
  end
end
