module SalesHelper

  # include Pagy::Frontend

  def status_badge_class(status)
    case status
    when 'pending' then 'bg-blue-100 text-blue-700'
    when 'paid' then 'bg-green-100 text-green-700'
    when 'cancelled' then 'bg-red-100 text-red-700'
    else 'bg-gray-100 text-gray-700'
    end
  end
end