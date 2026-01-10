class Avo::Resources::SkillEdge < Avo::BaseResource
  self.title = :description
  self.includes = [:source_skill, :target_skill, :roadmap]
  
  # Поиск по навыкам
  self.search = {
    query: -> {
      query.ransack(
        source_skill_title_cont: params[:q],
        target_skill_title_cont: params[:q],
        m: "or"
      ).result(distinct: false)
    }
  }
  
  # === ПОЛЯ ===
  def fields
    field :id, as: :id
    
    # Roadmap к которому принадлежит связь
    field :roadmap,
      as: :belongs_to,
      required: true,
      searchable: true,
      help: "Дорожная карта, к которой относится эта связь"
    
    # Исходный навык (откуда идёт стрелка)
    field :source_skill,
      as: :belongs_to,
      required: true,
      searchable: true,
      help: "Навык-источник (от него идёт стрелка)",
      display_with_link: true
    
    # Целевой навык (куда идёт стрелка)
    field :target_skill,
      as: :belongs_to,
      required: true,
      searchable: true,
      help: "Навык-цель (к нему идёт стрелка)",
      display_with_link: true
    
    # Тип связи
    field :edge_type,
      as: :select,
      options: {
        'prerequisite': 'Пререквизит (обязательное условие)',
        'related': 'Связанный навык (рекомендуется изучить вместе)',
        'optional': 'Опциональная связь (для расширения знаний)'
      },
      display_with_link: false,
      help: "Тип связи между навыками",
      default: 'prerequisite'
    
    # Даты
    field :created_at, as: :date_time, only_on: [:show]
    field :updated_at, as: :date_time, only_on: [:show]
  end
  
  # === ФИЛЬТРЫ ===
  def filters
    filter Avo::Filters::SelectFilter,
      name: :edge_type,
      arguments: {
        options: {
          'prerequisite': 'Пререквизит',
          'related': 'Связанный',
          'optional': 'Опциональный'
        }
      }
  end
end
