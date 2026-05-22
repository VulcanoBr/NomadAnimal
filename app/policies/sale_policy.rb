class SalePolicy < ApplicationPolicy
  def index?
    # Acesso à listagem depende do contexto (admin/staff/portal),
    # mas a policy permite se o usuário tiver namespace access.
    # O filtro real é via Scope.
    return true if user&.admin?
    return true if user&.employee?
    return true if user&.customer?
    false
  end

  def show?
    return true if user&.admin?
    return true if user&.employee? 
    # Cliente só vê suas próprias compras
    return true if user&.customer? && record.customer_id == user.customer&.id
    false
  end

  def create?
    return true if user&.admin?
    return true if user&.employee?
    return true if user&.customer? # Via portal
    false
  end

  def cancel?
    user&.admin?
  end

  def confirm_payment?
    user&.admin? || user&.employee?
  end

  class Scope < Scope
    def resolve
      if user&.admin?
        scope.all
      elsif user&.employee?
        # Funcionário vê vendas que ele realizou? Ou todas?
        # Regra atual: staff vê tudo ou só as dele?
        # Controller Staff anterior via: .where(user_id: current_user)
        # Vamos manter essa regra no Scope:
        scope.where(user_id: user.id)
      elsif user&.customer?
        scope.where(customer_id: user.customer&.id)
      else
        scope.none
      end
    end
  end
end
