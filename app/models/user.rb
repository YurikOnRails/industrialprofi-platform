class User < ApplicationRecord
  has_secure_password
  has_many :sessions, dependent: :destroy
  has_many :memberships, dependent: :destroy
  has_many :organizations, through: :memberships
  has_many :user_progresses, dependent: :destroy

  normalizes :email_address, with: ->(e) { e.strip.downcase }
  
  validates :email_address, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  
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
end
