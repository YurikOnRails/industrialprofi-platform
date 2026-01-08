class Avo::Resources::Organization < Avo::BaseResource
  self.title = :name
  self.includes = []

  def fields
    field :id, as: :id
    field :name, as: :text
    field :inn, as: :text
    field :tier, as: :select, options: { 0 => 'Free', 1 => 'Pro', 2 => 'Enterprise' }
    
    field :users, as: :has_many
  end
end
