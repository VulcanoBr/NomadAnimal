# app/helpers/stock_movements_helper.rb
module StockMovementsHelper
  def movement_color(type)
    case type
    when 'restock', 'return' then 'text-green-600'
    when 'sale' then 'text-blue-600'
    when 'loss', 'manual_adjustment' then 'text-amber-600'
    else 'text-slate-500'
    end
  end
end