class Appointment < ApplicationRecord
  belongs_to :customer
  belongs_to :pet
  belongs_to :service
  belongs_to :employee, class_name: "User", optional: true 
  belongs_to :sale, optional: true

  enum :status, { scheduled: 0, confirmed: 1, in_progress: 2, completed: 3, cancelled: 4 }


  validates :starts_at, :ends_at, presence: true
  validates :sale, presence: true, if: :confirmed_or_completed?
  validate :no_overlap_for_employee, if: :time_related_change?
  validate :starts_at_in_future, on: :create
  validate :no_overlap_for_pet, if: :time_related_change?
  validate :valid_status_transition, if: :will_save_change_to_status?

  before_validation :set_appointment_details, if: -> { starts_at.present? && service.present? }

  scope :for_day, ->(date) { where(starts_at: date.all_day) }
  scope :upcoming, -> { where("starts_at >= ?", Time.current).order(starts_at: :asc) }

  def cancellable?
    !completed?
  end

  private

  def valid_status_transition
    return if cancelled?

    previous_status = status_before_last_save || status_was

    case status
    when "in_progress"
      errors.add(:status, "must be confirmed first") unless previous_status == "confirmed"

    when "completed"
      unless %w[confirmed in_progress].include?(previous_status)
        errors.add(:status, "must be confirmed or in progress")
      end
    end
  end


  def time_related_change?
    starts_at_changed? ||
    ends_at_changed? ||
    pet_id_changed? ||
    employee_id_changed?
  end

  def confirmed_or_completed?
    confirmed? || in_progress? || completed?
  end

  def no_overlap_for_pet
    return unless starts_at && ends_at && pet_id

    overlapping = Appointment
      .where(pet_id: pet_id)
      .where.not(id: id)
      .where.not(status: :cancelled)
      .where("starts_at < ? AND ends_at > ?", ends_at, starts_at)

    if overlapping.exists?
      errors.add(:starts_at, "este pet já possui outro agendamento neste horário")
    end
  end

  def no_overlap_for_employee
    return unless starts_at && ends_at && employee # Verifica se o objeto employee existe

    overlapping = Appointment.where(employee_id: employee_id)
                            .where.not(id: id)
                            .where.not(status: :cancelled)
                            .where("starts_at < ? AND ends_at > ?", ends_at, starts_at)

    if overlapping.exists?
      errors.add(:starts_at, "conflita com outro agendamento do funcionário #{employee.email}")
    end
  end

  def set_appointment_details
    self.ends_at = starts_at + service.duration_minutes.minutes
    self.total_price = service.price if respond_to?(:total_price)
  end

  def starts_at_in_future
    if starts_at.present? && starts_at < Time.current
      errors.add(:starts_at, "não pode ser no passado")
    end
  end
  
end