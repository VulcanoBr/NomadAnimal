class ProductPolicy < ApplicationPolicy
  def index?
    # Todos podem ver lista de produtos, mas o scope filtra
    true
  end

  def show?
    if record.active?
      true
    else
      user&.admin? || user&.employee?
    end
  end

  def create?
    user&.admin?
  end

  def update?
    user&.admin?
  end

  def destroy?
    user&.admin?
  end

  def adjust_stock?
    user&.admin?
  end

  def toggle_active?
    user&.admin?
  end

  class Scope < Scope
    def resolve
      if user&.admin? || user&.employee?
        scope.all
      else
        scope.active
      end
    end
  end
end
