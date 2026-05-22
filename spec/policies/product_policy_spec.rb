require 'rails_helper'

RSpec.describe ProductPolicy do
  subject { described_class.new(user, product) }

  let(:product) { create(:product) }

  context 'being an admin' do
    let(:user) { create(:user, :admin) }

    it { is_expected.to permit_action(:index) }
    it { is_expected.to permit_action(:show) }
    it { is_expected.to permit_action(:create) }
    it { is_expected.to permit_action(:update) }
    it { is_expected.to permit_action(:destroy) }
    it { is_expected.to permit_action(:adjust_stock) }
  end

  context 'being an employee' do
    let(:user) { create(:user, :employee) }

    it { is_expected.to permit_action(:index) }
    it { is_expected.to permit_action(:show) }
    it { is_expected.to forbid_action(:create) }
    it { is_expected.to forbid_action(:update) }
    it { is_expected.to forbid_action(:destroy) }
    it { is_expected.to forbid_action(:adjust_stock) }
  end

  context 'being a customer' do
    let(:user) { create(:user, :customer_user) }

    it { is_expected.to permit_action(:index) }
    it { is_expected.to permit_action(:show) }
    it { is_expected.to forbid_action(:create) }
    it { is_expected.to forbid_action(:update) }
    it { is_expected.to forbid_action(:destroy) }
  end

  context 'scope' do
    let(:admin) { create(:user, :admin) }
    let(:customer) { create(:user, :customer_user) }
    let!(:active_product) { create(:product, active: true) }
    let!(:inactive_product) { create(:product, active: false) }

    it 'shows all products to admin' do
      scope = Pundit.policy_scope!(admin, Product)
      expect(scope).to include(active_product, inactive_product)
    end

    it 'shows only active products to customer' do
      scope = Pundit.policy_scope!(customer, Product)
      expect(scope).to include(active_product)
      expect(scope).not_to include(inactive_product)
    end
  end
end
