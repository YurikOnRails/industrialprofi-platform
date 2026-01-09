class Avo::Resources::Topic < Avo::BaseResource
  self.title = :title
  self.includes = [:roadmap, :skills]
  
  # Поиск по названию
  self.search = {
    query: -> {
      query.ransack(
        title_cont: params[:q],
        slug_cont: params[:q],
        m: "or"
      ).result(distinct: false)
    }
  }

  # === ПОЛЯ ===
  def fields
    field :id, as: :id
    
    # Название темы
    field :title, 
      as: :text,
      required: true,
      link_to_record: true,
      help: "Название темы или раздела"
    
    # URL slug
    field :slug, 
      as: :text,
      help: "URL-адрес темы",
      hide_on: [:index]
    
    # Позиция для сортировки
    field :position, 
      as: :number,
      min: 0,
      step: 1,
      help: "Порядок отображения (меньше = выше)"
    
    # Описание
    field :content, 
      as: :textarea,
      rows: 4,
      help: "Краткое описание темы",
      hide_on: [:index]
    
    # Даты создания и обновления
    field :created_at, as: :date_time, only_on: [:show]
    field :updated_at, as: :date_time, only_on: [:show]
    
    # Связи
    field :roadmap, 
      as: :belongs_to,
      required: true,
      searchable: true,
      help: "К какой дорожной карте относится эта тема"
    
    field :skills, 
      as: :has_many,
      searchable: true,
      help: "Навыки в этой теме"
  end
end
