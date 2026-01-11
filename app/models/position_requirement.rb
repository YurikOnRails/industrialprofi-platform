class PositionRequirement < ApplicationRecord
  belongs_to :organization
  belongs_to :skill
  belongs_to :position

  validates :required_level, inclusion: { in: 1..5 }, numericality: { only_integer: true }
  # Валидация уникальности навыка в рамках одной должности (исправленный баг)
  validates :skill_id, uniqueness: { scope: :position_id, message: "уже добавлен для этой должности" }

  scope :for_position, ->(position) { where(position: position) }
  scope :mandatory_only, -> { where(mandatory: true) }
  scope :by_level, ->(level) { where(required_level: level) }
end
