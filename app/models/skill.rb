# Модель для хранения навыков (бывший SkillNode)
# Используется для roadmap и матрицы компетенций
class Skill < ApplicationRecord
  # ActionText для богатого редактирования контента
  has_rich_text :content

  # Связи
  belongs_to :topic, optional: true
  has_many :user_progresses, dependent: :destroy
  has_many :users, through: :user_progresses

  # Валидации
  validates :key, presence: true, uniqueness: true,
            format: { with: /\A[a-z0-9_-]+\z/, message: "только строчные латинские буквы, цифры, дефис и подчеркивание" }
  validates :title, presence: true
  validates :category, presence: true
  validates :difficulty, numericality: { only_integer: true, in: 1..5 }, allow_nil: true
  validates :estimated_hours, numericality: { only_integer: true, greater_than: 0 }, allow_nil: true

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
