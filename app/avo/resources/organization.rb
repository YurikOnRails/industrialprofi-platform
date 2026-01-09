class Avo::Resources::Organization < Avo::BaseResource
  self.title = :name
  self.includes = [:users, :memberships]
  
  # Поиск по названию и ИНН
  self.search = {
    query: -> {
      query.ransack(
        name_cont: params[:q],
        inn_cont: params[:q],
        m: "or"
      ).result(distinct: false)
    }
  }

  # === ПОЛЯ ===
  def fields
    field :id, as: :id
    
    # Название организации
    field :name, 
      as: :text,
      required: true,
      link_to_record: true,
      help: "Полное название организации"
    
    # ИНН
    field :inn, 
      as: :text,
      required: false,
      help: "Идентификационный номер налогоплательщика"
    
    # Тарифный план
    field :tier, 
      as: :select,
      enum: {
        0 => "Free",
        1 => "Pro", 
        2 => "Enterprise"
      },
      display_with_value: true,
      placeholder: "Выберите тарифный план",
      help: "Тарифный план организации определяет доступные возможности"
    
    # Даты создания и обновления
    field :created_at, as: :date_time, only_on: [:show]
    field :updated_at, as: :date_time, only_on: [:show]
    
    # Связи
    field :users, 
      as: :has_many,
      through: :memberships,
      searchable: true
    
    field :memberships,
      as: :has_many,
      only_on: [:show]
    
    field :invites,
      as: :has_many,
      only_on: [:show]
  end
end
