# Членство пользователя в организации
# Пользователь может быть "свободным агентом" (без организации) или членом одной/нескольких организаций
class Membership < ApplicationRecord
  belongs_to :user
  belongs_to :organization

  # Упрощенная система ролей:
  # - admin: Владелец/Менеджер (платит, управляет, приглашает, видит матрицу прогресса)
  # - member: Инженер (учится, отмечает прогресс)
  enum :role, { admin: 0, member: 1 }

  # Валидации
  validates :user_id, uniqueness: { scope: :organization_id, message: "уже является членом этой организации" }
  validates :role, presence: true

  # Scopes
  scope :admins, -> { where(role: :admin) }
  scope :members, -> { where(role: :member) }

  # === RANSACK CONFIGURATION ===
  def self.ransackable_attributes(auth_object = nil)
    [ "id", "role", "created_at", "updated_at" ]
  end

  def self.ransackable_associations(auth_object = nil)
    [ "user", "organization" ]
  end
end
