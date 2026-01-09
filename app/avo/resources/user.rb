class Avo::Resources::User < Avo::BaseResource
  self.title = :email_address
  self.includes = [:organizations, :memberships]
  
  # Поиск по email
  self.search = {
    query: -> {
      query.ransack(
        email_address_cont: params[:q],
        m: "or"
      ).result(distinct: false)
    }
  }

  # === ПОЛЯ ===
  def fields
    field :id, as: :id
    
    # Аватарка пользователя (максимально сжатая)
    field :avatar, 
      as: :file, 
      is_image: true,
      accept: "image/jpeg,image/jpg,image/png,image/gif,image/webp",
      help: "Загрузите аватарку (max 2 МБ). Будет сжата для экономии памяти"
    
    # Email с ссылкой на просмотр
    field :email_address, 
      as: :text, 
      required: true,
      link_to_record: true,
      help: "Основной email пользователя"
    
    # Поле для пароля (только при создании/редактировании)
    field :password, 
      as: :password,
      only_on: [:new, :edit],
      required: false,
      help: "Оставьте пустым для сохранения текущего пароля"
    
    # Супер-админ
    field :super_admin, 
      as: :boolean, 
      name: "Супер-Админ",
      help: "Полный доступ ко всей системе"
    
    # Даты создания и обновления
    field :created_at, as: :date_time, only_on: [:show]
    field :updated_at, as: :date_time, only_on: [:show]
    
    # Связи
    field :organizations, 
      as: :has_many,
      through: :memberships,
      searchable: true
    
    field :memberships, 
      as: :has_many,
      only_on: [:show]
    
    field :user_progresses,
      as: :has_many,
      only_on: [:show]
  end
end
