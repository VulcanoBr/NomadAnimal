class AppointmentSlotsService
  def self.call(date:, service:, pet:)
    new(date, service, pet).call
  end

  def initialize(date, service, pet)
    @date         = date
    @service      = service
    @pet          = pet
    @duration     = service.duration_minutes.minutes
    @service_type = service.service_type
  end

  # ======================
  # PUBLIC
  # ======================
  def call
    available_times.map do |time|
      {
        time: time.strftime("%H:%M"),
        starts_at: time,
        ends_at: time + @duration
      }
    end
  end

  # ======================
  # PRIVATE
  # ======================
  private

  # 🔹 Gera todos os slots do dia e remove os indisponíveis
  def available_times
    start_time = Time.zone.parse("#{@date} 09:00")
    end_time   = Time.zone.parse("#{@date} 18:00")

    all_slots = (start_time.to_i..end_time.to_i)
                  .step(30.minutes)
                  .map { |t| Time.zone.at(t) }

    all_slots.reject { |time| slot_unavailable?(time) }
    
  end

  def pet_conflict?(start_time, end_time)
    return false unless @pet&.id

    Appointment
      .where(pet_id: @pet.id)
      .where.not(status: :cancelled)
      .where("starts_at < ? AND ends_at > ?", end_time, start_time)
      .exists?
  end

  # 🔹 Regra central: decide se um slot é inválido
  def slot_unavailable?(start_time)
    end_time = start_time + @duration

    service_type_conflict?(start_time, end_time) ||
      pet_conflict?(start_time, end_time)
  end

  # ==================================================
  # 🔸 CONFLITO POR TIPO DE SERVIÇO (grooming/vet)
  # ==================================================
  def service_type_conflict?(start_time, end_time)
    appointments_for_day.any? do |appointment|
      appointment_start = appointment.starts_at
      appointment_end   = appointment.ends_at

      start_time < appointment_end && end_time > appointment_start
    end
  end

  def appointments_for_day
    @appointments_for_day ||= Appointment
      .joins(:service)
      .where(
        starts_at: start_of_day..end_of_day,
        services: { service_type: @service_type }
      )
      .where.not(status: :cancelled)
  end

  # ==================================================
  # 🔸 HELPER DE SOBREPOSIÇÃO (reutilizável)
  # ==================================================
  def overlap?(appointment, start_time, end_time)
    appointment_start = appointment.starts_at
    appointment_end   = appointment.ends_at

    start_time < appointment_end && end_time > appointment_start
  end

  # ==================================================
  # 🔸 QUERIES ISOLADAS (performance + clareza)
  # ==================================================
  def appointments_for_service_type
    @appointments_for_service_type ||= Appointment
      .joins(:service)
      .where(
        starts_at: start_of_day..end_of_day,
        services: { service_type: @service_type }
      )
      .where.not(status: :cancelled)
  end

  def appointments_for_pet
    @appointments_for_pet ||= Appointment
      .where(
        pet_id: @pet.id,
        starts_at: start_of_day..end_of_day
      )
      .where.not(status: :cancelled)
  end

  def start_of_day
    Time.zone.parse(@date.to_s).beginning_of_day
  end

  def end_of_day
    Time.zone.parse(@date.to_s).end_of_day
  end
end
