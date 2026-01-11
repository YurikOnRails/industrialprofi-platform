# Прогресс пользователя по конкретному навыку и компетенциям
class UserProgress < ApplicationRecord
  belongs_to :user
  belongs_to :skill
  belongs_to :verifier, class_name: "User", foreign_key: "verified_by", optional: true

  # Active Storage для сертификатов
  has_one_attached :certificate_file

  # Статусы прогресса:
  # - not_started: Еще не начат
  # - in_progress: В процессе изучения
  # - submitted: Отметил как изученное (ждет подтверждения админа)
  # - completed: Подтверждено админом / завершено
  enum :status, { not_started: 0, in_progress: 1, submitted: 2, completed: 3 }
  
  # Уровни компетенций (0-5):
  # - none: 0 - нет компетенции
  # - beginner: 1 - начальный
  # - intermediate: 2 - средний
  # - advanced: 3 - продвинутый
  # - expert: 4 - эксперт
  # - master: 5 - мастер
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

  # Скоупы для прогресса
  scope :pending_verification, -> { where(status: :submitted, verified_by: nil) }
  scope :verified, -> { where(status: :completed).where.not(verified_by: nil) }
  scope :by_organization, ->(org) { joins(user: :memberships).where(memberships: { organization_id: org.id }) }
  scope :recent, -> { order(updated_at: :desc) }
  scope :with_associations, -> { includes(:user, :skill) }
  
  # Скоупы для компетенций
  scope :with_competency, -> { where.not(competency_level: 0) }
  scope :expiring_soon, -> { where('certificate_expiry_date <= ? AND certificate_expiry_date >= ?', 30.days.from_now, Date.current) }
  scope :expired, -> { where('certificate_expiry_date < ?', Date.current) }
  scope :required_for_position, -> { where(required_for_position: true) }
  scope :experts, -> { where(competency_level: [4, 5]) }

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
  
  # === МЕТОДЫ ДЛЯ КОМПЕТЕНЦИЙ ===
  
  # Проверка истечения сертификата
  def certificate_expired?
    certificate_expiry_date.present? && certificate_expiry_date < Date.current
  end
  
  # Проверка скорого истечения сертификата (в течение 30 дней)
  def certificate_expiring_soon?
    certificate_expiry_date.present? && 
    certificate_expiry_date.between?(Date.current, 30.days.from_now)
  end
  
  # Статус компетенции для отображения
  def competency_status
    return :expired if certificate_expired?
    return :expiring_soon if certificate_expiring_soon?
    return :achieved if competency_level_expert? || competency_level_master?
    :active
  end
  
  # Бейдж компетенции с цветом и иконкой
  def competency_badge
    status = competency_status
    level = competency_level.to_sym
    
    {
      status: status,
      level: level,
      color: competency_color(status, level),
      icon: competency_icon(status, level),
      label: competency_label(level)
    }
  end
  
  private
  
  def competency_color(status, level)
    return 'red' if status == :expired
    return 'amber' if status == :expiring_soon
    
    case level
    when :none then 'slate'
    when :beginner then 'blue'
    when :intermediate then 'cyan'
    when :advanced then 'green'
    when :expert then 'amber'
    when :master then 'purple'
    else 'slate'
    end
  end
  
  def competency_icon(status, level)
    return '!' if status == :expired
    return '⚠' if status == :expiring_soon
    return '●' if level == :master
    return '◆' if level == :expert
    return '▲' if level == :advanced
    return '◐' if level == :intermediate
    return '○' if level == :beginner
    ''
  end
  
  def competency_label(level)
    case level
    when :none then 'Нет компетенции'
    when :beginner then 'Начальный'
    when :intermediate then 'Средний'
    when :advanced then 'Продвинутый'
    when :expert then 'Эксперт'
    when :master then 'Мастер'
    else 'Неизвестно'
    end
  end

  private

  def set_completed_at
    # Используем символ вместо строки для сравнения
    if submitted? && completed_at.nil?
      self.completed_at = Time.current
    end
  end
end

