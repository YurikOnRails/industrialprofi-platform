class User < ApplicationRecord
  has_secure_password
  has_many :sessions, dependent: :destroy
  has_many :memberships, dependent: :destroy
  has_many :organizations, through: :memberships
  has_many :user_progresses, dependent: :destroy
  belongs_to :position, optional: true

  # Helper для отображения имени
  def full_name
    [ first_name, last_name ].compact.join(" ").presence || email_address.split("@").first
  end

  # Active Storage для аватарок с максимальным сжатием
  has_one_attached :avatar do |attachable|
    # Предельно маленькие размеры для минимума памяти
    # thumb - для списков в AVO (32x32, quality 70)
    attachable.variant :thumb, resize_to_fill: [ 32, 32, { crop: :center } ],
                               preprocessed: true,
                               saver: { quality: 70, strip: true }

    # small - для карточек (64x64, quality 75)
    attachable.variant :small, resize_to_fill: [ 64, 64, { crop: :center } ],
                               preprocessed: true,
                               saver: { quality: 75, strip: true }

    # medium - для профилей (96x96, quality 80)
    attachable.variant :medium, resize_to_fill: [ 96, 96, { crop: :center } ],
                                preprocessed: true,
                                saver: { quality: 80, strip: true }
  end

  normalizes :email_address, with: ->(e) { e.strip.downcase }

  validates :email_address, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }


  # Валидация аватарки
  validate :avatar_validation

  # === RANSACK CONFIGURATION ===
  # Разрешенные атрибуты для поиска (исключаем password_digest!)
  def self.ransackable_attributes(auth_object = nil)
    [ "id", "email_address", "super_admin", "created_at", "updated_at" ]
  end

  def self.ransackable_associations(auth_object = nil)
    [ "sessions", "memberships", "organizations", "user_progresses" ]
  end

  # === HELPER МЕТОДЫ ДЛЯ ПРОВЕРКИ СТАТУСА ===

  # Свободный агент (студент) — пользователь без организации
  def free_agent?
    memberships.none?
  end

  # Является ли админом хотя бы в одной организации
  def admin_anywhere?
    memberships.admin.any?
  end

  # Является ли админом в конкретной организации
  def admin_of?(organization)
    memberships.find_by(organization: organization)&.admin?
  end

  # Является ли членом (не админом) в конкретной организации
  def member_of?(organization)
    memberships.find_by(organization: organization)&.member?
  end

  # Все организации, где пользователь является админом
  def admin_organizations
    organizations.joins(:memberships).where(memberships: { user_id: id, role: :admin })
  end

  # Все организации, где пользователь является обычным членом
  def member_organizations
    organizations.joins(:memberships).where(memberships: { user_id: id, role: :member })
  end

  # === МЕТОДЫ ДЛЯ РАБОТЫ С НАВЫКАМИ ===

  # Получить прогресс по конкретному навыку
  def progress_for_skill(skill)
    user_progresses.find_by(skill: skill)
  end

  # Количество завершенных навыков
  def completed_skills_count
    user_progresses.completed.count
  end

  # Процент изученных навыков
  def skills_progress_percentage
    total = Skill.count
    return 0 if total.zero?

    completed = completed_skills_count
    (completed.to_f / total * 100).round
  end

  # Навыки, ожидающие подтверждения (для админа)
  def skills_pending_verification_in_organization(organization)
    # Получаем всех пользователей организации
    org_user_ids = organization.users.pluck(:id)

    # Находим все навыки, ожидающие подтверждения
    UserProgress.where(user_id: org_user_ids)
                .pending_verification
                .includes(:user, :skill)
  end

  # === МЕТОДЫ ДЛЯ DASHBOARD ===
  # Примечание: Базовая статистика вынесена в UserStatisticsService

  # Роадмапы, по которым есть прогресс (оптимизированный запрос)
  def active_roadmaps
    Roadmap.joins(topics: { skills: :user_progresses })
           .where(user_progresses: { user_id: id })
           .distinct
  end

  # Процент прогресса по конкретному роадмапу (оптимизированный запрос)
  def roadmap_progress(roadmap)
    # Кешируем результат для избежания повторных запросов
    @roadmap_progress ||= {}
    @roadmap_progress[roadmap.id] ||= calculate_roadmap_progress(roadmap)
  end

  # Количество завершенных топиков в роадмапе
  # Упрощенная версия для лучшей совместимости с SQLite
  def completed_topics_in_roadmap(roadmap)
    # Загружаем топики с навыками одним запросом (eager loading)
    topics_with_skills = roadmap.topics.includes(:skills)

    # Получаем ID всех завершенных навыков пользователя в этом роадмапе
    completed_skill_ids = user_progresses.completed
                                         .joins(skill: :topic)
                                         .where(topics: { roadmap_id: roadmap.id })
                                         .pluck(:skill_id)

    # Считаем топики где все навыки завершены
    topics_with_skills.count do |topic|
      skill_ids = topic.skills.pluck(:id)
      next false if skill_ids.empty?

      # Проверяем: все ли навыки топика в списке завершенных?
      (skill_ids - completed_skill_ids).empty?
    end
  end

  private

  def calculate_roadmap_progress(roadmap)
    total_skills = roadmap.topics.joins(:skills).count("skills.id")
    return 0 if total_skills.zero?

    completed_skills = user_progresses.completed
                                      .joins(skill: :topic)
                                      .where(topics: { roadmap_id: roadmap.id })
                                      .count

    ((completed_skills.to_f / total_skills) * 100).round
  end

  def avatar_validation
    return unless avatar.attached?

    # Только изображения
    unless avatar.content_type.in?(%w[image/jpeg image/jpg image/png image/gif image/webp])
      errors.add(:avatar, "должен быть изображением (JPG, PNG, GIF, WebP)")
    end

    # Максимум 2 МБ (для минимизации нагрузки)
    if avatar.byte_size > 2.megabytes
      errors.add(:avatar, "не должен превышать 2 МБ")
    end
  end
end
