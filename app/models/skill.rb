# Модель для хранения навыков (бывший SkillNode)
# Используется для roadmap и матрицы компетенций
class Skill < ApplicationRecord
  # ActionText для богатого редактирования контента
  has_rich_text :content
  
  # Связи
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
  scope :basics, -> { where(category: 'basics') }
  scope :protocols, -> { where(category: 'protocols') }
  scope :ide, -> { where(category: 'ide') }
  scope :advanced, -> { where(category: 'advanced') }
  
  # Helper методы
  def difficulty_label
    case difficulty
    when 1 then '⭐ Начальный'
    when 2 then '⭐⭐ Базовый'
    when 3 then '⭐⭐⭐ Средний'
    when 4 then '⭐⭐⭐⭐ Продвинутый'
    when 5 then '⭐⭐⭐⭐⭐ Эксперт'
    else 'Не указано'
    end
  end
  
  def completion_percentage
    total_users = users.count
    return 0 if total_users.zero?
    
    completed_users = user_progresses.where(status: [:submitted, :completed]).count
    (completed_users.to_f / total_users * 100).round
  end
end
