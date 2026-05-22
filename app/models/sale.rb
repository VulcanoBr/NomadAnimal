# app/models/sale.rb
class Sale < ApplicationRecord
  belongs_to :customer
  belongs_to :user # Vendedor
  belongs_to :appointment, optional: true
  has_many :sale_items, dependent: :destroy
  has_many :financial_transactions
  
  # Permite criar itens da venda junto com a venda (PDV)
  accepts_nested_attributes_for :sale_items, allow_destroy: true

  enum :status, { pending: 0, paid: 1, cancelled: 2 }

  validates :customer_id, presence: true
  validates :discount_amount, numericality: { greater_than_or_equal_to: 0 }
  validates :customer, presence: true
  validates :appointment, presence: true, if: :from_appointment?
  validates :status, inclusion: { in: statuses.keys }
  validate :must_have_at_least_one_item
  validate :discount_cannot_exceed_subtotal

  # before_validation :calculate_total

  scope :recent, -> { order(created_at: :desc) }

  def create_financial_entry(method, user: )
    FinancialTransaction.create!(
      sale: self,
      user: user,
      amount: self.total_amount,
      transaction_type: :income, # Receita
      payment_method: method,
      description: "Venda ##{id} - #{customer&.name || 'Consumidor Final'}",
      paid_at: Time.current
    )
  end

  private

  def from_appointment?
    appointment.present?
  end

  def must_have_at_least_one_item
    if sale_items.reject(&:marked_for_destruction?).empty?
      errors.add(:base, "A venda deve conter pelo menos um item.")
    end
  end

  def discount_cannot_exceed_subtotal
    # Re-implement simple subtotal check for validation if needed, or rely on Service.
    # But for validation it's good to checking validity.
    # We need subtotal method though.
    if discount_amount.present? && discount_amount > subtotal_calc
      errors.add(:discount_amount, "não pode ser maior que o subtotal da venda")
    end
  end
  
  def subtotal_calc
    sale_items.sum { |item| (item.quantity || 0) * (item.unit_price || 0) }
  end

end
