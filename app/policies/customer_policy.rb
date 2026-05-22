class CustomerPolicy < ApplicationPolicy
  def index?
    user&.admin? || user&.employee?
  end

  def show?
    user&.admin? || user&.employee? || (user&.customer? && user.customer == record)
  end

  # Ação customizada para buscar pets de um cliente (usado no agendamento)
  def pets?
    user&.admin? || user&.employee? || (user&.customer? && user.customer == record)
  end

  def create?
    user&.admin? || user&.employee?
  end

  def update?
    user&.admin? || user&.employee? || (user&.customer? && user.customer == record)
  end

  def destroy?
    user&.admin?
  end

  class Scope < Scope
    def resolve
      if user&.admin? || user&.employee?
        scope.all
      elsif user&.customer?
        scope.where(id: user.customer&.id)
      else
        scope.none
      end
    end
  end
end
