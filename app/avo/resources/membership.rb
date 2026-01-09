# This resource has been generated to enable Rails' resource routes.
# More information on https://docs.avohq.io/3.0/resources.html
class Avo::Resources::Membership < Avo::BaseResource
  self.title = :id
  self.includes = [:user, :organization]
  
  # Поиск не нужен для membership (просто связующая таблица)
  
  # === ПОЛЯ ===
  def fields
    field :id, as: :id
    
    # Связи
    field :user,
      as: :belongs_to,
      searchable: true,
      help: "Пользователь"
    
    field :organization,
      as: :belongs_to,
      searchable: true,
      help: "Организация"
    
    # Роль в организации
    field :role,
      as: :text,
      help: "Роль пользователя в организации (например: admin, member)"
    
    # Даты
    field :created_at, as: :date_time, only_on: [:show]
    field :updated_at, as: :date_time, only_on: [:show]
  end
end
