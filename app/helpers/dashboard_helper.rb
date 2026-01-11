# frozen_string_literal: true

module DashboardHelper
  # Классы для статусных бейджей
  STATUS_BADGE_CLASSES = {
    "green" => "bg-emerald-50 text-emerald-700 ring-emerald-600/20",
    "orange" => "bg-amber-50 text-amber-700 ring-amber-600/20",
    "yellow" => "bg-yellow-50 text-yellow-700 ring-yellow-600/20",
    "gray" => "bg-slate-50 text-slate-700 ring-slate-600/20"
  }.freeze

  # Возвращает CSS классы для статусного бейджа
  def status_badge_class(color)
    STATUS_BADGE_CLASSES[color] || STATUS_BADGE_CLASSES["gray"]
  end

  # Рендерит статусный бейдж
  def render_status_badge(progress)
    badge = progress.status_badge
    content_tag(:span, badge[:label],
                class: "inline-flex items-center rounded-md px-2 py-1 text-xs font-medium ring-1 ring-inset uppercase tracking-tighter #{status_badge_class(badge[:color])}")
  end

  # Рендерит прогресс-бар
  def render_progress_bar(percentage, label: "Прогресс обучения")
    content_tag(:div, class: "mt-4") do
      concat(content_tag(:div, class: "flex justify-between text-xs font-medium text-slate-500 mb-1") do
        concat(content_tag(:span, label))
        concat(content_tag(:span, "#{percentage}%"))
      end)
      concat(content_tag(:div, class: "w-full bg-slate-100 rounded-full h-1.5") do
        content_tag(:div, "", class: "bg-blue-600 h-1.5 rounded-full", style: "width: #{percentage}%")
      end)
    end
  end

  # Форматирует имя пользователя из email
  def user_display_name(user)
    user.email_address.split("@").first.capitalize
  end

  # Рендерит бейдж организации
  def render_organization_badge(organization)
    if organization.present?
      content_tag(:span, "Организация: #{organization.name}",
                  class: "inline-flex items-center rounded-full bg-blue-50 px-2 py-1 text-xs font-medium text-blue-700 ring-1 ring-inset ring-blue-700/10")
    else
      content_tag(:span, "Свободный агент",
                  class: "inline-flex items-center rounded-full bg-slate-50 px-2 py-1 text-xs font-medium text-slate-700 ring-1 ring-inset ring-slate-700/10")
    end
  end

  # Форматирует дату для отображения
  def format_activity_date(date)
    return "" unless date

    date.strftime("%d %b %Y")
  end
end
