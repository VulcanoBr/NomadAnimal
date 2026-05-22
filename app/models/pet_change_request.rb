# app/models/pet_change_request.rb
class PetChangeRequest < ApplicationRecord
  belongs_to :pet
  belongs_to :customer
  belongs_to :processed_by, class_name: "User", optional: true

  enum :request_type, { data_update: 0, deceased: 1, transfer: 2 }
  enum :status, { pending: 0, approved: 1, rejected: 2 }

  ALLOWED_FIELDS = %w[name breed birth_date weight gender observations]

  validates :proposed_changes, presence: true, if: :data_update?

  validates :request_type, :status, presence: true

  # Método para executar a mudança de fato
  def apply_changes!(admin_user)
    return unless pending?

    ActiveRecord::Base.transaction do
      case request_type
      when "data_update"
        pet.update!(proposed_changes)
      when "deceased"
        pet.update!(status: :inactive, observations: "#{pet.observations}\n[ÓBITO REGISTRADO EM #{Time.current}]")
      when "transfer"
        # Lógica para transferência (poderia mudar o customer_id)
      end

      update!(
        status: :approved,
        processed_by: admin_user,
        processed_at: Time.current
      )
    end
  end
end