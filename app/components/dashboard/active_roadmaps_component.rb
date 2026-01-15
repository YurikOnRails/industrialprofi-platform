# frozen_string_literal: true

module Dashboard
  class ActiveRoadmapsComponent < ApplicationComponent
    def initialize(presenter:)
      @presenter = presenter
      @roadmaps = presenter.active_roadmaps
    end
  end
end
