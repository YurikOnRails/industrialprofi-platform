class Topic < ApplicationRecord
  # === АССОЦИАЦИИ ===
  belongs_to :roadmap
  has_many :skills, -> { order(position: :asc) }, dependent: :destroy

  # === ВАЛИДАЦИИ ===
  validates :title, presence: true

  # === RANSACK CONFIGURATION ===
  # Разрешенные атрибуты для поиска через Ransack
  def self.ransackable_attributes(auth_object = nil)
    ["id", "title", "slug", "content", "position", "created_at", "updated_at"]
  end

  def self.ransackable_associations(auth_object = nil)
    ["roadmap", "skills"]
  end
end
