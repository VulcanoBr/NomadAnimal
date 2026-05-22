class StaffAccessPolicy < Struct.new(:user, :staff_access)
  def access?
    user&.employee? || user&.admin?
  end
end
