# app/helpers/pet_change_requests_helper.rb
module PetChangeRequestsHelper
  def request_type_color(type)
    case type
    when 'deceased' 
      'bg-red-600 text-white' # Crítico
    when 'transfer' 
      'bg-purple-100 text-purple-700' # Atenção
    when 'data_update' 
      'bg-blue-100 text-blue-700' # Informativo
    else 
      'bg-slate-100 text-slate-700'
    end
  end
end