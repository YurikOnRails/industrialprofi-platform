class Avo::Resources::Skill < Avo::BaseResource
  self.title = :title
  self.includes = [:topic, :user_progresses]
  
  # Поиск по названию и ключу
  self.search = {
    query: -> {
      query.ransack(
        title_cont: params[:q],
        key_cont: params[:q],
        category_cont: params[:q],
        m: "or"
      ).result(distinct: false)
    }
  }

  # === ПОЛЯ ===
  def fields
    field :id, as: :id
    
    # Название навыка
    field :title, 
      as: :text,
      required: true,
      link_to_record: true,
      help: "Название навыка или компетенции"
    
    # Уникальный ключ
    field :key, 
      as: :text,
      required: true,
      help: "Уникальный URL ключ (только a-z, 0-9, дефис и подчеркивание)",
      hide_on: [:index]
    
    # Категория
    field :category, 
      as: :text,
      required: true,
      help: "Например: basics, advanced, tools (используется для цвета на roadmap)"
    
    # Сложность (1-5)
    field :difficulty, 
      as: :number,
      min: 1,
      max: 5,
      step: 1,
      help: "Уровень сложности от 1 (легко) до 5 (сложно)"
    
    # Примерное время изучения
    field :estimated_hours, 
      as: :number,
      min: 1,
      step: 1,
      help: "Примерное количество часов для изучения"
    
    # Позиция для сортировки
    field :position, 
      as: :number,
      min: 0,
      step: 1,
      help: "Порядок отображения внутри темы",
      only_on: [:edit]
    
    # Контент (rich text через ActionText)
    field :content, 
      as: :textarea,
      rows: 10,
      help: "Подробное описание навыка, материалы для изучения"
    
    # JSON данные для позиционирования на диаграмме
    field :position_data, 
      as: :code,
      language: "json",
      help: "JSON с координатами для Mermaid диаграммы",
      hide_on: [:index]
    
    # Даты создания и обновления
    field :created_at, as: :date_time, only_on: [:show]
    field :updated_at, as: :date_time, only_on: [:show]
    
    # Связи
    field :topic, 
      as: :belongs_to,
      searchable: true,
      help: "К какой теме относится этот навык"
    
    field :user_progresses,
      as: :has_many,
      only_on: [:show],
      help: "Прогресс пользователей по этому навыку"
  end
end
