class Avo::Resources::Topic < Avo::BaseResource
  self.title = :title
  self.includes = [:roadmap]
  # self.search_query = -> { scope.ransack(title_cont: params[:q], m: "or").result(distinct: false) }

  def fields
    field :id, as: :id
    field :title, as: :text, required: true, link_to_resource: true
    field :slug, as: :text, hide_on: [:index]
    field :position, as: :number
    field :content, as: :textarea, hide_on: [:index]
    
    field :roadmap, as: :belongs_to, required: true
    field :skills, as: :has_many
  end
end
