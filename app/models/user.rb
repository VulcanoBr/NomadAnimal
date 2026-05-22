class User < ApplicationRecord
  has_secure_password
  has_many :sessions, dependent: :destroy
  has_many :service_expertises, dependent: :destroy
  has_many :services, through: :service_expertises
  has_many :medical_records
  has_one :customer, dependent: :destroy
  has_many :appointments, foreign_key: :employee_id, dependent: :nullify

  enum :role, { admin: 0, employee: 1, customer: 2 }
  # enum :function, { admin: 0, staff: 1, veterinario: 2, customer: 3 }

  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :password, allow_nil: true, length: { minimum: 8 }

  # Rails 8: Token para recuperação de senha
  generates_token_for :password_reset, expires_in: 15.minutes do
    password_salt&.last(10)
  end

  def expert_in?(service)
    services.include?(service)
  end
  
end