# frozen_string_literal: true

module CompetencyHelper
  # Цвета для уровней компетенций
  COMPETENCY_COLORS = {
    'none' => { bg: 'bg-slate-100', text: 'text-slate-600', ring: 'ring-slate-300', hover: 'hover:bg-slate-200' },
    'beginner' => { bg: 'bg-blue-100', text: 'text-blue-700', ring: 'ring-blue-400', hover: 'hover:bg-blue-200' },
    'intermediate' => { bg: 'bg-cyan-100', text: 'text-cyan-700', ring: 'ring-cyan-400', hover: 'hover:bg-cyan-200' },
    'advanced' => { bg: 'bg-green-100', text: 'text-green-700', ring: 'ring-green-400', hover: 'hover:bg-green-200' },
    'expert' => { bg: 'bg-amber-100', text: 'text-amber-700', ring: 'ring-amber-400', hover: 'hover:bg-amber-200' },
    'master' => { bg: 'bg-purple-100', text: 'text-purple-700', ring: 'ring-purple-400', hover: 'hover:bg-purple-200' }
  }.freeze
  
  # Цвета для статусов сертификатов
  STATUS_COLORS = {
    'expired' => { bg: 'bg-red-100', icon: '!', text: 'text-red-700', ring: 'ring-red-600' },
    'expiring_soon' => { bg: 'bg-amber-100', icon: '⚠', text: 'text-amber-700', ring: 'ring-amber-600' },
    'achieved' => { bg: 'bg-green-100', icon: '✓', text: 'text-green-700', ring: 'ring-green-600' },
    'active' => { bg: 'bg-blue-100', icon: '◐', text: 'text-blue-700', ring: 'ring-blue-600' }
  }.freeze
  
  # Возвращает CSS классы для ячейки компетенции
  def competency_cell_class(progress)
    return 'bg-slate-100 hover:bg-slate-200' unless progress
    
    badge = progress.competency_badge
    status = badge[:status].to_s
    level = badge[:level].to_s
    
    if status == 'expired'
      'bg-red-100 ring-2 ring-red-600 hover:bg-red-200'
    elsif status == 'expiring_soon'
      'bg-amber-100 ring-2 ring-amber-600 hover:bg-amber-200'
    else
      colors = COMPETENCY_COLORS[level] || COMPETENCY_COLORS['none']
      "#{colors[:bg]} #{colors[:hover]} ring-1 #{colors[:ring]}"
    end
  end
  
  # Возвращает title для ячейки компетенции
  def competency_cell_title(progress)
    return 'Нет компетенции' unless progress
    
    badge = progress.competency_badge
    title = "#{badge[:label]}"
    
    if progress.certificate_expiry_date
      title += " | Сертификат до: #{progress.certificate_expiry_date.strftime('%d.%m.%Y')}"
    end
    
    if progress.certificate_expired?
      title += " (ИСТЕК!)"
    elsif progress.certificate_expiring_soon?
      title += " (истекает скоро)"
    end
    
    title
  end
  
  # Возвращает иконку для ячейки компетенции
  def competency_cell_icon(progress)
    return '+' unless progress
    
    badge = progress.competency_badge
    badge[:icon]
  end
  
  # Рендерит статистическую карточку
  def render_stat_card(title, value, icon, color = 'blue')
    content_tag(:div, class: "relative overflow-hidden rounded-lg bg-white px-4 pb-12 pt-5 shadow sm:px-6 sm:pt-6") do
      concat(content_tag(:dt) do
        concat(content_tag(:div, class: "absolute rounded-md bg-#{color}-600 p-3") do
          content_tag(:svg, class: "h-6 w-6 text-white", fill: "none", viewBox: "0 0 24 24", stroke_width: "1.5", stroke: "currentColor") do
            raw(icon)
          end
        end)
        concat(content_tag(:p, title, class: "ml-16 truncate text-sm font-medium text-slate-500 uppercase tracking-wide"))
      end)
      concat(content_tag(:dd, class: "ml-16 flex items-baseline pb-6 sm:pb-7") do
        content_tag(:p, value, class: "text-2xl font-semibold text-slate-900")
      end)
    end
  end
end
