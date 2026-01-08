class Avo::Resources::Roadmap < Avo::BaseResource
  self.title = :title
  self.includes = []

  def fields
    field :id, as: :id
    field :title, as: :text
    field :slug, as: :text
    field :description, as: :textarea
    
    # Управление топиками/навыками. 
    # Если в модели Roadmap есть has_many :topics, то это работает.
    # Если мы хотим управлять Skills, то нужна связь through (topics -> skills) или прямая.
    # В текущей схеме: Roadmap has_many Topics. Topic has rich text content.
    # Модель Skill (Node) - отдельная сущность, на которую возможно ссылаются topics?
    # Проверим модели, но пока добавим Topics как has_many.
    field :topics, as: :has_many
  end
end
