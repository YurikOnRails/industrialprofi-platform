class Avo::Resources::Skill < Avo::BaseResource
  self.title = :title
  self.includes = [:topic, :roadmap, :user_progresses, :incoming_edges, :outgoing_edges]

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

    # Markdown контент (заменили ActionText на обычный Markdown)
    field :content,
      as: :markdown,
      help: "Подробное описание навыка в формате Markdown (поддерживает заголовки, списки, таблицы, код)"

    # JSON данные для позиционирования на диаграмме
    field :position_data,
      as: :code,
      language: "json",
      help: "JSON с координатами для React Flow (редактируется через визуальный редактор)",
      hide_on: [:index]

    # Даты создания и обновления
    field :created_at, as: :date_time, only_on: [:show]
    field :updated_at, as: :date_time, only_on: [:show]
    
    # Количество связей (edges) - виртуальное поле только для индекса
    field :edges_count, 
      as: :number,
      only_on: [:index],
      sortable: false do
        record.incoming_edges.count + record.outgoing_edges.count
      end

    # Связи
    field :topic,
      as: :belongs_to,
      searchable: true,
      help: "К какой теме относится этот навык (опционально)"
    
    # Прямая связь с roadmap
    field :roadmap,
      as: :belongs_to,
      searchable: true,
      help: "Roadmap (если навык принадлежит напрямую, а не через topic)"

    # Входящие связи (пререквизиты)
    field :incoming_edges,
      as: :has_many,
      only_on: [:show],
      help: "Навыки, которые являются пререквизитами для этого"
    
    # Исходящие связи (зависимые навыки)
    field :outgoing_edges,
      as: :has_many,
      only_on: [:show],
      help: "Навыки, для которых этот является пререквизитом"

    field :user_progresses,
      as: :has_many,
      only_on: [:show],
      help: "Прогресс пользователей по этому навыку"
  end
end

