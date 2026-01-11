class PositionRequirement < ApplicationRecord
  belongs_to :organization
  belongs_to :skill
  
  validates :position_name, presence: true
  validates :required_level, inclusion: { in: 1..5 }, numericality: { only_integer: true }
  validates :skill_id, uniqueness: { scope: :organization_id, message: "уже добавлен для этой организации" }
  
  scope :for_position, ->(position_name) { where(position_name: position_name) }
  scope :mandatory_only, -> { where(mandatory: true) }
  scope :by_level, ->(level) { where(required_level: level) }
  
  # Возвращает все уникальные должности в организации
  def self.position_names_for(organization)
    where(organization: organization).distinct.pluck(:position_name).sort
  end
end
