# Прогресс пользователя по конкретному навыку и компетенциям
class UserProgress < ApplicationRecord
  include HasCompetency

  belongs_to :user
  belongs_to :skill
  belongs_to :verifier, class_name: "User", foreign_key: "verified_by", optional: true

  # Статусы прогресса:
  # - not_started: Еще не начат
  # - in_progress: В процессе изучения
  # - submitted: Отметил как изученное (ждет подтверждения админа)
  # - completed: Подтверждено админом / завершено
  enum :status, { not_started: 0, in_progress: 1, submitted: 2, completed: 3 }

  # Уровни компетенций (0-5) - определены в HasCompetency concern
  enum :competency_level, {
    none: 0,
    beginner: 1,
    intermediate: 2,
    advanced: 3,
    expert: 4,
    master: 5
  }, prefix: true

  # Валидации
  validates :user_id, uniqueness: { scope: :skill_id, message: "уже имеет прогресс по этому навыку" }
  validates :status, presence: true

  # Валидации для компетенций (после определения enum)
  validates :certificate_number,
            presence: true,
            if: -> { certificate_expiry_date.present? }

  # Скоупы для прогресса (компетенции в HasCompetency concern)
  scope :pending_verification, -> { where(status: :submitted, verified_by: nil) }
  scope :verified, -> { where(status: :completed).where.not(verified_by: nil) }
  scope :by_organization, ->(org) { joins(user: :memberships).where(memberships: { organization_id: org.id }) }
  scope :recent, -> { order(updated_at: :desc) }
  scope :with_associations, -> { includes(:user, :skill) }
  scope :required_for_position, -> { where(required_for_position: true) }

  # Скоупы для допусков (certificates)
  scope :expired, -> { where("certificate_expiry_date < ?", Date.current) }
  scope :expiring_soon, -> { where("certificate_expiry_date BETWEEN ? AND ?", Date.current, 30.days.from_now) }
  scope :valid_certificates, -> { where("certificate_expiry_date > ?", 30.days.from_now) }

  # Callbacks
  before_update :set_completed_at, if: :will_save_change_to_status?

  # Helper методы

  # Проверяет, ждет ли навык подтверждения админом
  def pending_verification?
    submitted? && verified_by.nil?
  end

  # Подтверждает навык (вызывается админом)
  def verify!(admin_user)
    update!(
      status: :completed,
      verified_by: admin_user.id,
      verified_at: Time.current
    )
  end

  # Отклоняет подтверждение (возвращает в процесс)
  def reject!
    update!(
      status: :in_progress,
      verified_by: nil,
      verified_at: nil
    )
  end

  # Статус для отображения (с иконкой)
  def status_badge
    case status.to_sym
    when :not_started
      { color: "gray", icon: "○", label: "Не начато" }
    when :in_progress
      { color: "yellow", icon: "◐", label: "В процессе" }
    when :submitted
      { color: "orange", icon: "◎", label: "Ожидает подтверждения" }
    when :completed
      { color: "green", icon: "●", label: "Подтверждено" }
    end
  end

  # Можно ли редактировать запись (для допусков)
  # Подтверждённые допуски редактировать нельзя
  def can_be_edited?
    !completed? || verified_by.nil?
  end

  # Количество дней до истечения допуска
  def days_until_expiry
    return nil unless certificate_expiry_date
    (certificate_expiry_date - Date.current).to_i
  end

  # Статус допуска для отображения
  def permit_status
    return :no_date unless certificate_expiry_date

    days = days_until_expiry
    if days < 0
      :expired
    elsif days <= 30
      :expiring_soon
    else
      :valid
    end
  end

  # === МЕТОДЫ ДЛЯ КОМПЕТЕНЦИЙ ===
  # Все методы компетенций перенесены в HasCompetency concern

  private

  def set_completed_at
    # Используем символ вместо строки для сравнения
    if submitted? && completed_at.nil?
      self.completed_at = Time.current
    end
  end
end
