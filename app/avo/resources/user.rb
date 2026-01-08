class Avo::Resources::User < Avo::BaseResource
  self.title = :email_address
  self.includes = []
  # self.search_query = -> do
  #   scope.ransack(id_eq: params[:q], m: "or").result(distinct: false)
  # end

  def fields
    field :id, as: :id
    # Аватарка (если есть ActiveStorage, иначе можно заглушку или gravatar)
    # field :avatar, as: :file, is_image: true, rounded: true
    
    field :email_address, as: :text, link_to_resource: true
    field :super_admin, as: :boolean, name: "Супер-Админ"
    
    field :organizations, as: :has_many
  end
end
