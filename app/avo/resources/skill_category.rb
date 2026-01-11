class Avo::Resources::SkillCategory < Avo::BaseResource
  # self.includes = []
  # self.attachments = []
  # self.search = {
  #   query: -> { query.ransack(id_eq: q, m: "or").result(distinct: false) }
  # }

  def fields
    field :id, as: :id
    field :name, as: :text
    field :slug, as: :text
    field :description, as: :textarea
    field :position, as: :number
    field :icon, as: :text
    field :color, as: :text
  end
end
