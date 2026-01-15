# frozen_string_literal: true

module Dashboard
  module Stats
    class GridComponent < ApplicationComponent
      def initialize(stats:)
        @stats = stats
      end
    end
  end
end
