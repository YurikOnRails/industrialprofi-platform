class Avo::Resources::SkillCustomization < Avo::BaseResource
  # self.includes = []
  # self.attachments = []
  # self.search = {
  #   query: -> { query.ransack(id_eq: q, m: "or").result(distinct: false) }
  # }

  def fields
    field :id, as: :id
    field :organization, as: :belongs_to
    field :skill, as: :belongs_to
    field :comment, as: :textarea
    field :custom_frequency, as: :number
  end
end
