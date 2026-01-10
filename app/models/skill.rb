# Модель для хранения навыков (бывший SkillNode)
# Используется для roadmap и матрицы компетенций
class Skill < ApplicationRecord
  # === АССОЦИАЦИИ ===
  
  # Навык может принадлежать topic или напрямую roadmap
  belongs_to :topic, optional: true
  belongs_to :roadmap, optional: true
  
  # Прогресс пользователей
  has_many :user_progresses, dependent: :destroy
  has_many :users, through: :user_progresses

  # === СВЯЗИ ГРАФА (Edges) ===
  
  # Исходящие связи: этот навык является пререквизитом для других
  has_many :outgoing_edges, 
           class_name: "SkillEdge", 
           foreign_key: :source_skill_id, 
           dependent: :destroy
  has_many :dependent_skills, 
           through: :outgoing_edges, 
           source: :target_skill

  # Входящие связи: этот навык требует других навыков
  has_many :incoming_edges, 
           class_name: "SkillEdge", 
           foreign_key: :target_skill_id, 
           dependent: :destroy
  has_many :prerequisite_skills, 
           through: :incoming_edges, 
           source: :source_skill

  # === ВАЛИДАЦИИ ===
  validates :key, presence: true, uniqueness: true,
            format: { with: /\A[a-z0-9_-]+\z/, message: "только строчные латинские буквы, цифры, дефис и подчеркивание" }
  validates :title, presence: true
  validates :category, presence: true
  validates :estimated_hours, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validates :difficulty, numericality: { only_integer: true, greater_than_or_equal_to: 1, less_than_or_equal_to: 5 }

  # === RANSACK CONFIGURATION ===
  def self.ransackable_attributes(auth_object = nil)
    ["id", "key", "title", "category", "difficulty", "estimated_hours", 
     "position", "created_at", "updated_at", "roadmap_id", "topic_id"]
  end

  def self.ransackable_associations(auth_object = nil)
    ["topic", "roadmap", "user_progresses", "outgoing_edges", "incoming_edges"]
  end

  # === СКОУПЫ ===
  scope :ordered, -> { order(:position, :title) }
  scope :by_category, ->(cat) { where(category: cat) }

  # === МЕТОДЫ ===
  
  # Процент выполнения навыка среди пользователей
  def completion_percentage
    total_users = users.count
    return 0 if total_users.zero?

    completed_users = user_progresses.where(status: [:submitted, :completed]).count
    (completed_users.to_f / total_users * 100).round
  end
  
  # Конвертация в формат узла React Flow
  def to_react_flow_node
    {
      id: key,
      type: "custom",
      position: position_data || { x: 0, y: 0 },
      data: {
        label: title,
        category: category,
        difficulty: difficulty,
        estimatedHours: estimated_hours,
        content: content,  # Теперь обычное текстовое поле с Markdown
        topicId: topic_id,
        topicTitle: topic&.title,
        roadmapId: roadmap_id || topic&.roadmap_id
      }
    }
  end
  
  # Получить roadmap навыка (напрямую или через topic)
  def get_roadmap
    roadmap || topic&.roadmap
  end
end
