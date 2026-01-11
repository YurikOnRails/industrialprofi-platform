# frozen_string_literal: true
# Concern для управления компетенциями
# Включает логику уровней, допусков и статусов
module HasCompetency
  extend ActiveSupport::Concern

  # Константы для уровней компетенций
  COMPETENCY_ACHIEVED_LEVEL = 3  # advanced
  COMPETENCY_EXPERT_LEVEL = 4    # expert

  # Константы для допусков
  CERTIFICATE_EXPIRY_WARNING_DAYS = 30

  # Конфигурация уровней компетенций
  LEVEL_CONFIG = {
    none: { value: 0, label: "Нет компетенции", icon: "", color: "slate" },
    beginner: { value: 1, label: "Начальный", icon: "○", color: "blue" },
    intermediate: { value: 2, label: "Средний", icon: "◐", color: "cyan" },
    advanced: { value: 3, label: "Продвинутый", icon: "▲", color: "green" },
    expert: { value: 4, label: "Эксперт", icon: "◆", color: "amber" },
    master: { value: 5, label: "Мастер", icon: "●", color: "purple" }
  }.freeze

  # Конфигурация статусов допусков
  STATUS_CONFIG = {
    expired: { icon: "!", color: "red" },
    expiring_soon: { icon: "⚠", color: "amber" },
    achieved: { icon: "✓", color: "green" },
    active: { icon: "◐", color: "blue" }
  }.freeze

  included do
    # Active Storage для допусков
    has_one_attached :certificate_file

    # Скоупы для компетенций
    scope :with_competency, -> { where.not(competency_level: 0) }
    scope :achieved, -> { where("competency_level >= ?", COMPETENCY_ACHIEVED_LEVEL) }
    scope :experts, -> { where("competency_level >= ?", COMPETENCY_EXPERT_LEVEL) }
    scope :expiring_soon, -> {
      where(certificate_expiry_date: Date.current..(Date.current + CERTIFICATE_EXPIRY_WARNING_DAYS.days))
    }
    scope :expired, -> { where("certificate_expiry_date < ?", Date.current) }
    scope :with_certificate, -> { where.not(certificate_expiry_date: nil) }
    scope :valid_certificates, -> { with_certificate.where("certificate_expiry_date >= ?", Date.current) }
  end

  # Методы экземпляра

  # Числовое значение уровня компетенции
  def competency_level_value
    self.class.competency_levels[competency_level] || 0
  end

  # Конфигурация текущего уровня
  def competency_config
    LEVEL_CONFIG[competency_level.to_sym] || LEVEL_CONFIG[:none]
  end

  # Конфигурация текущего статуса
  def status_config
    STATUS_CONFIG[competency_status]
  end

  # Проверки уровня
  def competency_achieved?
    competency_level_value >= COMPETENCY_ACHIEVED_LEVEL
  end

  def competency_expert?
    competency_level_value >= COMPETENCY_EXPERT_LEVEL
  end

  # Проверки допуска
  def certificate_expired?
    certificate_expiry_date.present? && certificate_expiry_date < Date.current
  end

  def certificate_expiring_soon?
    return false unless certificate_expiry_date.present?
    certificate_expiry_date.between?(Date.current, Date.current + CERTIFICATE_EXPIRY_WARNING_DAYS.days)
  end

  def certificate_valid?
    certificate_expiry_date.present? && certificate_expiry_date >= Date.current
  end

  # Статус компетенции для отображения
  def competency_status
    return :expired if certificate_expired?
    return :expiring_soon if certificate_expiring_soon?
    return :achieved if competency_expert?
    :active
  end

  # Бейдж компетенции с цветом и иконкой (упрощенная версия)
  def competency_badge
    config = competency_config
    status_cfg = status_config

    {
      status: competency_status,
      level: competency_level.to_sym,
      color: certificate_expired? ? "red" : (certificate_expiring_soon? ? "amber" : config[:color]),
      icon: certificate_expired? ? "!" : (certificate_expiring_soon? ? "⚠" : config[:icon]),
      label: config[:label]
    }
  end

  private

  def certificate_file_format
    return unless certificate_file.attached?

    allowed_types = %w[application/pdf image/png image/jpeg image/jpg]
    unless certificate_file.content_type.in?(allowed_types)
      errors.add(:certificate_file, "должен быть PDF или изображением (PNG, JPEG)")
    end

    if certificate_file.byte_size > 5.megabytes
      errors.add(:certificate_file, "не должен превышать 5MB")
    end
  end
end
  # Конфигурация уровней компетенций
  LEVEL_CONFIG = {
    none: { value: 0, label: "Нет компетенции", icon: "", color: "slate" },
    beginner: { value: 1, label: "Начальный", icon: "○", color: "blue" },
    intermediate: { value: 2, label: "Средний", icon: "◐", color: "cyan" },
    advanced: { value: 3, label: "Продвинутый", icon: "▲", color: "green" },
    expert: { value: 4, label: "Эксперт", icon: "◆", color: "amber" },
    master: { value: 5, label: "Мастер", icon: "●", color: "purple" }
  }.freeze

  # Конфигурация статусов допусков
  STATUS_CONFIG = {
    expired: { icon: "!", color: "red" },
    expiring_soon: { icon: "⚠", color: "amber" },
    achieved: { icon: "✓", color: "green" },
    active: { icon: "◐", color: "blue" }
  }.freeze

  included do
    # Active Storage для допусков
    has_one_attached :permit_file

    # Скоупы для компетенций
    scope :with_competency, -> { where.not(competency_level: 0) }
    scope :achieved, -> { where("competency_level >= ?", COMPETENCY_ACHIEVED_LEVEL) }
    scope :experts, -> { where("competency_level >= ?", COMPETENCY_EXPERT_LEVEL) }
    scope :expiring_soon, -> {
      where(permit_expiry_date: Date.current..(Date.current + PERMIT_EXPIRY_WARNING_DAYS.days))
    }
    scope :expired, -> { where("permit_expiry_date < ?", Date.current) }
    scope :with_permit, -> { where.not(permit_expiry_date: nil) }
    scope :valid_permits, -> { with_permit.where("permit_expiry_date >= ?", Date.current) }
  end

  # Методы экземпляра

  # Числовое значение уровня компетенции
  def competency_level_value
    self.class.competency_levels[competency_level] || 0
  end

  # Конфигурация текущего уровня
  def competency_config
    LEVEL_CONFIG[competency_level.to_sym] || LEVEL_CONFIG[:none]
  end

  # Конфигурация текущего статуса
  def status_config
    STATUS_CONFIG[competency_status]
  end

  # Проверки уровня
  def competency_achieved?
    competency_level_value >= COMPETENCY_ACHIEVED_LEVEL
  end

  def competency_expert?
    competency_level_value >= COMPETENCY_EXPERT_LEVEL
  end

  # Проверки допуска
  def permit_expired?
    permit_expiry_date.present? && permit_expiry_date < Date.current
  end

  def permit_expiring_soon?
    return false unless permit_expiry_date.present?
    permit_expiry_date.between?(Date.current, Date.current + PERMIT_EXPIRY_WARNING_DAYS.days)
  end

  def permit_valid?
    permit_expiry_date.present? && permit_expiry_date >= Date.current
  end

  # Статус компетенции для отображения
  def competency_status
    return :expired if permit_expired?
    return :expiring_soon if permit_expiring_soon?
    return :achieved if competency_expert?
    :active
  end

  # Бейдж компетенции с цветом и иконкой (упрощенная версия)
  def competency_badge
    config = competency_config
    status_cfg = status_config

    {
      status: competency_status,
      level: competency_level.to_sym,
      color: permit_expired? ? "red" : (permit_expiring_soon? ? "amber" : config[:color]),
      icon: permit_expired? ? "!" : (permit_expiring_soon? ? "⚠" : config[:icon]),
      label: config[:label]
    }
  end

  private

  def permit_file_format
    return unless permit_file.attached?

    allowed_types = %w[application/pdf image/png image/jpeg image/jpg]
    unless permit_file.content_type.in?(allowed_types)
      errors.add(:permit_file, "должен быть PDF или изображением (PNG, JPEG)")
    end

    if permit_file.byte_size > 5.megabytes
      errors.add(:permit_file, "не должен превышать 5MB")
    end
  end
end
