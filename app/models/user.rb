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
end
