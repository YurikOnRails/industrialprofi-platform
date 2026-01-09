class Avo::Resources::Roadmap < Avo::BaseResource
  self.title = :title
  self.includes = [:topics]
  
  # Поиск по названию и slug
  self.search = {
    query: -> {
      query.ransack(
        title_cont: params[:q],
        slug_cont: params[:q],
        description_cont: params[:q],
        m: "or"
      ).result(distinct: false)
    }
  }

  # === ПОЛЯ ===
  def fields
    field :id, as: :id
    
    # Название дорожной карты
    field :title, 
      as: :text,
      required: true,
      link_to_record: true,
      help: "Название профессии или направления"
    
    # URL slug
    field :slug, 
      as: :text,
      required: true,
      help: "URL-адрес для roadmap (например: plc-programmer)",
      hide_on: [:index]
    
    # Описание
    field :description, 
      as: :textarea,
      rows: 5,
      help: "Краткое описание дорожной карты"
    
    # Даты создания и обновления
    field :created_at, as: :date_time, only_on: [:show]
    field :updated_at, as: :date_time, only_on: [:show]
    
    # Связи
    field :topics, 
      as: :has_many,
      searchable: true,
      help: "Темы и разделы этой дорожной карты"
  end
end
