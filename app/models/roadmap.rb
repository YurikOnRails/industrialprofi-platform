class Roadmap < ApplicationRecord
  has_many :topics, -> { order(position: :asc) }, dependent: :destroy
  has_many :skills, dependent: :destroy

  # Разрешенные атрибуты для поиска через Ransack
  def self.ransackable_attributes(auth_object = nil)
    [ "id", "title", "slug", "description", "created_at", "updated_at" ]
  end

  def self.ransackable_associations(auth_object = nil)
    [ "topics" ]
  end
end
