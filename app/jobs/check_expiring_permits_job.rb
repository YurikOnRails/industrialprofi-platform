# frozen_string_literal: true

# Фоновая задача для проверки истекающих допусков
#
# UC-8: Уведомление об истекающем допуске
# UC-9: Пометка просроченного допуска
#
# Запускается ежедневно через Solid Queue recurring schedule.
# Проверяет все допуски и отправляет уведомления:
# - Сотруднику: когда допуск истекает в ближайшие 30 дней
# - Руководителю: когда допуск сотрудника просрочен
#
class CheckExpiringPermitsJob < ApplicationJob
  queue_as :default

  # Основной метод выполнения задачи
  def perform
    Rails.logger.info "🔍 [CheckExpiringPermitsJob] Начало проверки допусков..."

    check_expiring_permits
    check_expired_permits

    Rails.logger.info "✅ [CheckExpiringPermitsJob] Проверка завершена"
  end

  private

  # Проверяем допуски, истекающие в ближайшие 30 дней
  # Отправляем уведомление сотруднику
  def check_expiring_permits
    expiring = UserProgress.expiring_soon
                           .where.not(certificate_expiry_date: nil)
                           .includes(:user, :skill)

    Rails.logger.info "   Истекающих допусков: #{expiring.count}"

    expiring.each do |permit|
      # Пропускаем если уведомление уже отправлено за последние 7 дней
      # (избегаем спама)
      next if recently_notified?(permit, :expiring)

      NotificationMailer.permit_expiring(permit.user, permit).deliver_later
      mark_as_notified(permit, :expiring)

      Rails.logger.info "   📧 Уведомление: #{permit.user.email_address} — #{permit.skill.title}"
    end
  end

  # Проверяем просроченные допуски
  # Отправляем уведомление сотруднику и руководителям
  def check_expired_permits
    expired = UserProgress.expired
                          .where.not(certificate_expiry_date: nil)
                          .includes(:user, skill: :skill_category)

    Rails.logger.info "   Просроченных допусков: #{expired.count}"

    expired.each do |permit|
      # Пропускаем если уведомление уже отправлено за последние 7 дней
      next if recently_notified?(permit, :expired)

      # Уведомляем сотрудника
      NotificationMailer.permit_expired(permit.user, permit).deliver_later

      # Уведомляем руководителей организаций сотрудника
      notify_managers_about_expired(permit)

      mark_as_notified(permit, :expired)

      Rails.logger.info "   📧 Просрочен: #{permit.user.email_address} — #{permit.skill.title}"
    end
  end

  # Отправляем уведомление всем руководителям сотрудника
  def notify_managers_about_expired(permit)
    permit.user.organizations.each do |org|
      org.admins.each do |manager|
        NotificationMailer.permit_expired_to_manager(manager, permit.user, permit).deliver_later
      end
    end
  end

  # Проверяем, было ли уведомление отправлено за последние 7 дней
  # Используем поле notes для хранения метаданных (простое решение для MVP)
  def recently_notified?(permit, notification_type)
    return false if permit.notes.blank?

    # Формат: "notified_expiring:2024-01-01,notified_expired:2024-01-02"
    matches = permit.notes.match(/notified_#{notification_type}:(\d{4}-\d{2}-\d{2})/)
    return false unless matches

    last_notified = Date.parse(matches[1])
    (Date.current - last_notified).to_i < 7
  rescue StandardError
    false
  end

  # Помечаем, что уведомление отправлено
  def mark_as_notified(permit, notification_type)
    current_notes = permit.notes || ""
    new_entry = "notified_#{notification_type}:#{Date.current}"

    # Обновляем существующую запись или добавляем новую
    if current_notes.include?("notified_#{notification_type}:")
      updated_notes = current_notes.gsub(/notified_#{notification_type}:\d{4}-\d{2}-\d{2}/, new_entry)
    else
      updated_notes = [ current_notes, new_entry ].reject(&:blank?).join(",")
    end

    permit.update_column(:notes, updated_notes)
  end
end
