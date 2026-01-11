# Настройки навыка для конкретной организации
# Позволяет компании переопределить частоту пересдачи и добавить комментарий
class SkillCustomization < ApplicationRecord
  belongs_to :organization
  belongs_to :skill

  validates :skill_id, uniqueness: { scope: :organization_id, message: "уже имеет настройки для этой организации" }
  validates :custom_frequency, numericality: { only_integer: true, greater_than: 0 }, allow_nil: true

  # Разрешенные атрибуты для поиска через Ransack
  def self.ransackable_attributes(auth_object = nil)
    [ "id", "comment", "custom_frequency", "organization_id", "skill_id", "created_at", "updated_at" ]
  end

  def self.ransackable_associations(auth_object = nil)
    [ "organization", "skill" ]
  end
end
