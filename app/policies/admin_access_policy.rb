class AdminAccessPolicy < Struct.new(:user, :admin_access)
  def access?
    user&.admin?
  end
end
