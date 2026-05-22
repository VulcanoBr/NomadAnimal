class Customer < ApplicationRecord
  belongs_to :user, optional: true
  has_many :pets, dependent: :destroy
  has_many :appointments
  has_many :sales
  has_many :pet_change_requests, dependent: :destroy

  validates :name, :cpf, :email, :phone, :zip_code, presence: true
  validates :cpf, :email, uniqueness: true
  validate :cpf_must_be_valid

  scope :of_month, ->(date) { where(created_at: date.all_month) }
  scope :active, -> { where(active: true) }

  private

  def cpf_must_be_valid
    return if cpf.blank?

    normalized_cpf = cpf.gsub(/\D/, "")

    unless CPF.valid?(normalized_cpf)
      errors.add(:cpf, "inválido")
    end
  end
  
end