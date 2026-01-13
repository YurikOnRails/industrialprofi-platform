# frozen_string_literal: true

# Mailer для отправки уведомлений в системе
#
# UC-8: Уведомления об истекающих допусках
# UC-9: Уведомления о просроченных допусках
#
# Отправка email:
# - Сотруднику: когда его допуск истекает
# - Руководителю: когда допуск сотрудника просрочен или на проверке
#
class NotificationMailer < ApplicationMailer
  default from: "notify@industrialprofi.com"

  # Уведомление сотруднику: допуск скоро истекает
  #
  # @param user [User] сотрудник
  # @param permit [UserProgress] допуск, который истекает
  def permit_expiring(user, permit)
    @user = user
    @permit = permit
    @days_left = permit.days_until_expiry

    mail(
      to: user.email_address,
      subject: "⚠️ Ваш допуск «#{permit.skill.title}» истекает через #{@days_left} дней"
    )
  end

  # Уведомление руководителю: допуск сотрудника просрочен
  #
  # @param manager [User] руководитель
  # @param employee [User] сотрудник
  # @param permit [UserProgress] просроченный допуск
  def permit_expired_to_manager(manager, employee, permit)
    @manager = manager
    @employee = employee
    @permit = permit

    mail(
      to: manager.email_address,
      subject: "🔴 Просрочен допуск у #{employee.email_address}: #{permit.skill.title}"
    )
  end

  # Уведомление сотруднику: допуск просрочен
  #
  # @param user [User] сотрудник
  # @param permit [UserProgress] просроченный допуск
  def permit_expired(user, permit)
    @user = user
    @permit = permit

    mail(
      to: user.email_address,
      subject: "🔴 Ваш допуск «#{permit.skill.title}» просрочен!"
    )
  end

  # Уведомление руководителю: новый допуск на проверку
  #
  # @param manager [User] руководитель
  # @param employee [User] сотрудник, добавивший допуск
  # @param permit [UserProgress] допуск на проверку
  def permit_verification_needed(manager, employee, permit)
    @manager = manager
    @employee = employee
    @permit = permit

    mail(
      to: manager.email_address,
      subject: "📋 Новый допуск на проверку от #{employee.email_address}"
    )
  end

  # Уведомление руководителю: навык на проверку
  #
  # @param manager [User] руководитель
  # @param employee [User] сотрудник
  # @param progress [UserProgress] навык на проверку
  def skill_verification_needed(manager, employee, progress)
    @manager = manager
    @employee = employee
    @progress = progress

    mail(
      to: manager.email_address,
      subject: "📝 Навык на проверку от #{employee.email_address}: #{progress.skill.title}"
    )
  end

  # Уведомление сотруднику: допуск подтверждён
  #
  # @param user [User] сотрудник
  # @param permit [UserProgress] подтверждённый допуск
  # @param manager [User] кто подтвердил
  def permit_verified(user, permit, manager)
    @user = user
    @permit = permit
    @manager = manager

    mail(
      to: user.email_address,
      subject: "✅ Ваш допуск «#{permit.skill.title}» подтверждён"
    )
  end

  # Уведомление сотруднику: допуск отклонён
  #
  # @param user [User] сотрудник
  # @param permit [UserProgress] отклонённый допуск
  # @param reason [String] причина отклонения
  def permit_rejected(user, permit, reason = nil)
    @user = user
    @permit = permit
    @reason = reason

    mail(
      to: user.email_address,
      subject: "❌ Ваш допуск «#{permit.skill.title}» отклонён"
    )
  end
end
