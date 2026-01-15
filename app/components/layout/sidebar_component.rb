# frozen_string_literal: true

module Layout
  class SidebarComponent < ApplicationComponent
    def initialize(organization: nil)
      @organization = organization
    end
  end
end
