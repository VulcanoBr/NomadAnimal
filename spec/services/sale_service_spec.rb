require 'rails_helper'

RSpec.describe SaleService do
  let(:admin) { create(:user, :admin) }
  let(:customer) { create(:customer) }
  let(:product) { create(:product, price: 100.0, stock_quantity: 10) }
  
  describe '.create_direct_sale' do
    let(:valid_params) do
      {
        customer_id: customer.id,
        sale_items_attributes: [
          { itemable_id: product.id, itemable_type: 'Product', quantity: 2, unit_price: product.price }
        ]
      }
    end

    it 'creates a paid sale and updates inventory' do
      sale = described_class.create_direct_sale(sale_params: valid_params, user: admin, payment_method: :cash)
      
      expect(sale).to be_persisted
      expect(sale).to be_paid
      expect(sale.total_amount).to eq(200.0)
      expect(product.reload.stock_quantity).to eq(8)
    end

    it 'creates a financial transaction' do
      expect {
        described_class.create_direct_sale(sale_params: valid_params, user: admin, payment_method: :cash)
      }.to change(FinancialTransaction, :count).by(1)
    end

    it 'raises error if insufficient stock' do
      product.update!(stock_quantity: 1)
      expect {
        described_class.create_direct_sale(sale_params: valid_params, user: admin, payment_method: :cash)
      }.to raise_error(SaleService::SaleError, /Estoque insuficiente/)
    end
  end

  describe '.confirm_payment!' do
    let(:sale) { create(:sale, status: :pending, total_amount: 100.0) }
    
    it 'changes status to paid and creates financial entry' do
      expect {
        described_class.confirm_payment!(sale: sale, user: admin, payment_method: :pix)
      }.to change(FinancialTransaction, :count).by(1)
      
      expect(sale.reload).to be_paid
    end
  end

  describe '.void!' do
    let(:sale) { create(:sale, :paid, total_amount: 100.0) }
    let!(:item) { create(:sale_item, sale: sale, itemable: product, quantity: 2) }

    before do
      # Simulate stock removal from original sale
      product.update!(stock_quantity: 8) 
    end

    it 'cancels the sale, refunds inventory and creates expense transaction' do
      sale.reload # Recarrega para incluir o sale_item adicionado pelo let!

      expect {
        described_class.void!(sale: sale, user: admin, reason: "Defeito")
      }.to change(FinancialTransaction, :count).by(1) # Expense transaction

      expect(sale.reload).to be_cancelled
      expect(product.reload.stock_quantity).to eq(10) # 8 + 2 returned
      
      transaction = FinancialTransaction.last
      expect(transaction.transaction_type).to eq('expense')
      expect(transaction.amount).to eq(100.0)
    end
  end
end
