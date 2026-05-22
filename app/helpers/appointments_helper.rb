# app/helpers/appointments_helper.rb
module AppointmentsHelper
  def status_border_color(status)
    case status
    when 'scheduled' then 'border-blue-500'
    when 'confirmed' then 'border-indigo-500'
    when 'in_progress' then 'border-yellow-500'
    when 'completed' then 'border-green-500'
    when 'cancelled' then 'border-red-500'
    else 'border-slate-300'
    end
  end

  def status_bg_color(status)
    case status
    when 'scheduled' then 'bg-blue-100 text-blue-700 hover:bg-blue-200'
    when 'confirmed' then 'bg-indigo-100 text-indigo-700 hover:bg-indigo-200'
    when 'in_progress' then 'bg-yellow-100 text-yellow-700 hover:bg-yellow-200'
    when 'completed' then 'bg-green-100 text-green-700 hover:bg-green-200'
    when 'cancelled' then 'bg-red-100 text-red-700 hover:bg-red-200'
    else 'bg-slate-100 text-slate-700'
    end
  end

  def can_write_medical_records?(user)
    # Verifica se o usuário tem algum serviço de 'Vacinação' ou 'Consulta' na sua expertise
    user.services.any? { |s| s.name.downcase.include?('consulta') || s.name.downcase.include?('vacina') } || user.admin?
  end
  
end