# app/helpers/application_helper.rb
module ApplicationHelper

  # include Pagy::Frontend

  def status_color_class(status)
    case status
    when 'scheduled' then 'bg-yellow-400 text-blue-700'
    when 'confirmed' then 'bg-green-100 text-green-700'
    when 'in_progress' then 'bg-blue-100 text-yellow-700'
    when 'completed' then 'bg-gray-100 text-gray-700'
    when 'cancelled' then 'bg-red-100 text-red-700'
    else 'bg-gray-100 text-gray-700'
    end
  end

  def category_color(category)
    case category
    when 'checkup' then 'bg-blue-100 text-blue-700'
    when 'vaccine' then 'bg-green-100 text-green-700'
    when 'surgery' then 'bg-red-100 text-red-700'
    when 'exam' then 'bg-purple-100 text-purple-700'
    else 'bg-slate-100 text-slate-700'
    end
  end

  def stock_status_badge(product)
    case product
    when 'true''bg-blue-100 text-blue-700'
    when 'false' 'bg-red-100 text-red-700'
    else 'bg-slate-100 text-slate-700'
    end
  end

  def nav_link_class(path)
    base = "flex items-center px-4 py-2 text-sm font-medium rounded-lg transition-colors "
    if current_page?(path)
      base + "bg-indigo-600 text-white"
    else
      base + "text-gray-600 hover:bg-indigo-50 hover:text-indigo-600"
    end
  end

  def product_icon(category_name)
    case category_name
    when /Ração/i, /Alimentação/i then '🍖'
    when /Higiene/i, /Beleza/i then '🧴'
    when /Brinquedo/i then '🎾'
    when /Acessório/i then '🎀'
    when /Cama/i, /Camas/i then '🏠'
    when /Medicamento/i then '💊'
    else '📦'
    end
  end

  def can_write_medical_records?(user)
    # Lógica: O usuário é admin OU possui expertise em serviços de 'Consulta' ou 'Vacina'
    user.admin? || user.services.any? { |s| s.name.downcase.match?(/consulta|vacina|exame|cirurgia/) }
  end

end