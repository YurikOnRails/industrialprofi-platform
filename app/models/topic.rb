class Topic < ApplicationRecord
  belongs_to :roadmap
  has_many :skills, -> { order(position: :asc) }, dependent: :destroy
  
  # Разрешенные атрибуты для поиска через Ransack
  def self.ransackable_attributes(auth_object = nil)
    ["id", "title", "slug", "content", "position", "created_at", "updated_at"]
  end
  
  def self.ransackable_associations(auth_object = nil)
    ["roadmap", "skills"]
  end
  
  has_many :user_progresses, dependent: :destroy
end
