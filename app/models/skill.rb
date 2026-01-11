# Модель для хранения навыков (бывший SkillNode)
# Используется для roadmap и матрицы компетенций
class Skill < ApplicationRecord
  # ActionText для богатого редактирования контента
  has_rich_text :content

  # Связи
  belongs_to :topic, optional: true
  belongs_to :skill_category, optional: true
  
  # Graph Associations
  has_many :skill_dependencies, foreign_key: :from_skill_id, dependent: :destroy
  has_many :next_skills, through: :skill_dependencies, source: :to_skill

  has_many :inverse_skill_dependencies, class_name: "SkillDependency", foreign_key: :to_skill_id, dependent: :destroy
  has_many :prerequisite_skills, through: :inverse_skill_dependencies, source: :from_skill

  has_many :user_progresses, dependent: :destroy
  has_many :users, through: :user_progresses
  has_many :position_requirements, dependent: :destroy

  # Валидации
  validates :key, presence: true, uniqueness: true,
            format: { with: /\A[a-z0-9_-]+\z/, message: "только строчные латинские буквы, цифры, дефис и подчеркивание" }
  validates :title, presence: true
  validates :category, presence: true
  validates :estimated_hours, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validates :difficulty, numericality: { only_integer: true, greater_than_or_equal_to: 1, less_than_or_equal_to: 5 }

  # === RANSACK CONFIGURATION ===
  # Разрешенные атрибуты для поиска через Ransack
  def self.ransackable_attributes(auth_object = nil)
    [ "id", "key", "title", "category", "difficulty", "estimated_hours", "position", "created_at", "updated_at" ]
  end

  def self.ransackable_associations(auth_object = nil)
    [ "topic", "user_progresses" ]
  end

  # Скоупы для удобной работы
  scope :ordered, -> { order(:position, :title) }
  scope :by_category, ->(cat) { where(category: cat) }

  # Helper методы
  def completion_percentage
    total_users = users.count
    return 0 if total_users.zero?

    completed_users = user_progresses.where(status: [ :submitted, :completed ]).count
    (completed_users.to_f / total_users * 100).round
  end
end
