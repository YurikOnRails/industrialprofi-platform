class Avo::Resources::PositionRequirement < Avo::BaseResource
  # self.includes = []
  # self.attachments = []
  # self.search = {
  #   query: -> { query.ransack(id_eq: q, m: "or").result(distinct: false) }
  # }

  def fields
    field :id, as: :id
    field :position_name, as: :text
    field :organization, as: :belongs_to
    field :skill, as: :belongs_to
    field :required_level, as: :number
    field :mandatory, as: :boolean
  end
end
