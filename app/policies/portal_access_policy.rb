class PortalAccessPolicy < Struct.new(:user, :portal_access)
  def access?
    user&.customer? && user&.customer&.present?
  end
end
