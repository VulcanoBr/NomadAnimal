require 'rails_helper'

RSpec.describe InventoryService do
  let(:admin) { create(:user, :admin) }
  let(:product) { create(:product, stock_quantity: 10) }

  describe '.adjust!' do
    context 'when adding stock' do
      it 'increases the product stock quantity' do
        expect {
          described_class.adjust!(product: product, quantity: 5, type: :restock, user: admin)
        }.to change { product.reload.stock_quantity }.by(5)
      end

      it 'creates a stock movement' do
        expect {
          described_class.adjust!(product: product, quantity: 5, type: :restock, user: admin)
        }.to change(StockMovement, :count).by(1)

        movement = StockMovement.last
        expect(movement.quantity).to eq(5)
        expect(movement.movement_type).to eq('restock')
      end
    end

    context 'when removing stock' do
      it 'decreases the product stock quantity' do
        expect {
          described_class.adjust!(product: product, quantity: -3, type: :sale, user: admin)
        }.to change { product.reload.stock_quantity }.by(-3)
      end

      it 'raises error if stock is insufficient' do
        product.update!(stock_quantity: 2)
        expect {
          described_class.adjust!(product: product, quantity: -3, type: :sale, user: admin)
        }.to raise_error(InventoryService::InventoryError, /Estoque insuficiente/)
      end
    end

    context 'when quantity is zero' do
      it 'raises an error' do
        expect {
          described_class.adjust!(product: product, quantity: 0, type: :manual_adjustment, user: admin)
        }.to raise_error(InventoryService::InventoryError, /Quantidade não pode ser zero/)
      end
    end
  end
end
