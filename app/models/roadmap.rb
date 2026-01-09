class Roadmap < ApplicationRecord
  # === АССОЦИАЦИИ ===
  has_many :topics, -> { order(position: :asc) }, dependent: :destroy
  has_many :skills, dependent: :nullify  # Прямые навыки roadmap (не через topics)
  has_many :skill_edges, dependent: :destroy
  
  # Все навыки roadmap (через topics + прямые)
  has_many :topic_skills, through: :topics, source: :skills

  # === ВАЛИДАЦИИ ===
  validates :title, presence: true
  validates :slug, presence: true, uniqueness: true

  # === RANSACK CONFIGURATION ===
  # Разрешенные атрибуты для поиска через Ransack
  def self.ransackable_attributes(auth_object = nil)
    ["id", "title", "slug", "description", "created_at", "updated_at"]
  end

  def self.ransackable_associations(auth_object = nil)
    ["topics", "skills", "skill_edges"]
  end
  
  # === МЕТОДЫ ===
  
  # Получить все навыки roadmap (через topics и прямые)
  def all_skills
    Skill.where(id: skill_ids + topic_skills.pluck(:id)).distinct
  end
  
  # Конвертация в формат данных для React Flow
  def to_react_flow_data
    {
      nodes: all_skills.map(&:to_react_flow_node),
      edges: skill_edges.map(&:to_react_flow_edge)
    }
  end
end
