class Avo::Resources::Skill < Avo::BaseResource
  self.title = :title
  self.includes = []

  def fields
    field :id, as: :id
    field :title, as: :text
    field :key, as: :text, help: "Уникальный ключ URL"
    
    # Интеграция с Trix для контента (ActionText) (поле content не в базе, а в rich_text)
    field :content, as: :trix, always_show: true
    
    field :category, as: :text
    field :difficulty, as: :number
    
    # Поля position_data JSON
    field :position_data, as: :code, language: 'json'
  end
end
