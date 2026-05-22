class CreateFinancialTransactions < ActiveRecord::Migration[8.1]
  def change
    create_table :financial_transactions do |t|
      t.references :sale, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.integer :transaction_type, null: false # income, expense
      t.integer :payment_method,   null: false # cash, card, pix
      t.decimal :amount, precision: 10, scale: 2, null: false
      t.string :description
      t.datetime :paid_at
      t.timestamps
    end
  end
end