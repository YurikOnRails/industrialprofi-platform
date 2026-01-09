class Avo::Resources::Roadmap < Avo::BaseResource
  self.title = :title
  self.includes = []
  # self.search_query = -> { scope.ransack(title_cont: params[:q], m: "or").result(distinct: false) }

  def fields
    field :id, as: :id
    field :title, as: :text, link_to_resource: true
    field :slug, as: :text
    field :description, as: :textarea
    
    field :topics, as: :has_many
  end
end
