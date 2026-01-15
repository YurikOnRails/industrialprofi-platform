# frozen_string_literal: true

module Shared
  class StatCardComponent < ApplicationComponent
    renders_one :icon

    def initialize(title:, value:, color: :blue, icon_class: "w-6 h-6", **options)
      @title = title
      @value = value
      @color = color
      @icon_class = icon_class
      @options = options
    end

    def color_classes
      case @color.to_sym
      when :blue
        { bg: "bg-blue-100 dark:bg-blue-900", text: "text-blue-600 dark:text-blue-400" }
      when :yellow
        { bg: "bg-yellow-100 dark:bg-yellow-900", text: "text-yellow-600 dark:text-yellow-400" }
      when :indigo
        { bg: "bg-indigo-100 dark:bg-indigo-900", text: "text-indigo-600 dark:text-indigo-400" }
      when :gray
        { bg: "bg-gray-100 dark:bg-gray-700", text: "text-gray-600 dark:text-gray-400" }
      when :green
        { bg: "bg-green-100 dark:bg-green-900", text: "text-green-600 dark:text-green-400" }
      else
        { bg: "bg-blue-100 dark:bg-blue-900", text: "text-blue-600 dark:text-blue-400" }
      end
    end
  end
end
