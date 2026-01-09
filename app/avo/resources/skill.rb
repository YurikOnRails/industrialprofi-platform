class Avo::Resources::Skill < Avo::BaseResource
  self.title = :title
  self.includes = [:topic]
  # self.search_query = -> { scope.ransack(title_cont: params[:q], key_cont: params[:q], m: "or").result(distinct: false) }

  def fields
    field :id, as: :id
    field :title, as: :text, link_to_resource: true
    field :key, as: :text, help: "Unique URL key (slug)", hide_on: [:index]
    
    field :topic, as: :belongs_to
    
    field :category, as: :text, help: "Например: basics, advanced, tools (используется для цвета)"
    field :difficulty, as: :number, min: 1, max: 5
    field :estimated_hours, as: :number
    field :position, as: :number, hide_on: [:show]

    field :content, as: :trix, always_show: true
    
    field :position_data, as: :code, language: 'json', hide_on: [:index]
  end
end
