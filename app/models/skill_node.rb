# Модель для хранения навыков и их описаний для интерактивной дорожной карты
class SkillNode < ApplicationRecord
  # ActionText для богатого редактирования контента (поддержка форматирования, изображений и т.д.)
  has_rich_text :content
  
  # Валидации
  validates :key, presence: true, uniqueness: true, format: { with: /\A[a-z0-9_-]+\z/, message: "только строчные латинские буквы, цифры, дефис и подчеркивание" }
  validates :title, presence: true
  
  # Скоупы для удобной работы
  scope :ordered, -> { order(:title) }
end
