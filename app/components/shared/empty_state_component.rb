# frozen_string_literal: true

module Shared
  class EmptyStateComponent < ApplicationComponent
    renders_one :icon
    renders_one :action

    def initialize(title:, description:)
      @title = title
      @description = description
    end
  end
end
