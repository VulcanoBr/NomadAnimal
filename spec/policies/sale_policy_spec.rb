require 'rails_helper'

RSpec.describe SalePolicy do
  subject { described_class.new(user, sale) }

  let(:sale) { create(:sale) }

  context 'being an admin' do
    let(:user) { create(:user, :admin) }

    it { is_expected.to permit_action(:index) }
    it { is_expected.to permit_action(:create) }
    it { is_expected.to permit_action(:cancel) } # Admin can void
    it { is_expected.to permit_action(:confirm_payment) }
  end

  context 'being an employee' do
    let(:user) { create(:user, :employee) }

    it { is_expected.to permit_action(:index) }
    it { is_expected.to permit_action(:create) }
    it { is_expected.to forbid_action(:cancel) } # Staff cannot void by default
    it { is_expected.to permit_action(:confirm_payment) }
  end

  context 'being a customer' do
    let(:user) { create(:user, :customer_user) }
    let(:customer_profile) { create(:customer, user: user) }
    let(:sale) { create(:sale, customer: customer_profile, user: user) } # Own sale

    it { is_expected.to permit_action(:index) }
    it { is_expected.to permit_action(:create) } # Cart flow
    it { is_expected.to forbid_action(:cancel) }
    it { is_expected.to forbid_action(:confirm_payment) }
    
    context 'accessing other customer sale' do
      let(:other_sale) { create(:sale) }
      subject { described_class.new(user, other_sale) }
      
      it { is_expected.to forbid_action(:show) }
    end
  end
end
