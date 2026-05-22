class Service < ApplicationRecord
  has_many :appointments
  has_many :service_expertises, dependent: :destroy
  has_many :qualified_professionals, through: :service_expertises, source: :user

  enum :service_type, {
    grooming: "grooming",       # Estética/banho/tosa
    veterinary: "veterinary"    # Serviços médicos
  }
  
  validates :name, :price, :service_type, presence: true

  scope :active, -> { where(active: true) }

  def create_financial_entry(method)
    FinancialTransaction.create!(
      sale: self,
      amount: self.total_amount,
      transaction_type: :income,
      payment_method: method,
      description: "Venda ##{self.id} - #{self.customer&.name || 'Consumidor Final'}",
      paid_at: Time.current
    )
  end

end
