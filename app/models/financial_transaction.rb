# app/models/financial_transaction.rb
class FinancialTransaction < ApplicationRecord
  belongs_to :sale, optional: true
  belongs_to :user

  enum :transaction_type, { income: 0, refund: 1, expense: 2}
  enum :payment_method, { cash: 0, credit_card: 1, debit_card: 2, pix: 3, bank_transfer: 4 }

  validates :amount, :transaction_type, :payment_method, :paid_at, presence: true
  validates :amount, numericality: { greater_than: 0 }

  # Scopes para facilitar relatórios
  scope :of_month, ->(date) { where(paid_at: date.all_month) }
  scope :incomes, -> { where(transaction_type: :income) }
  scope :expenses, -> { where(transaction_type: :expense) }

  # Callback para garantir que despesas sejam registradas corretamente
  before_save :adjust_amount_by_type

  private

  def adjust_amount_by_type
    # Opcional: Você pode optar por armazenar despesas como valores negativos
    # mas manteremos positivo e usaremos o enum para a lógica de cálculo.
  end
end