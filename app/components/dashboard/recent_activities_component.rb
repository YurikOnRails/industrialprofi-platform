# frozen_string_literal: true

module Dashboard
  class RecentActivitiesComponent < ApplicationComponent
    def initialize(activities:)
      @activities = activities
    end

    def status_badge(progress)
      case progress.status.to_sym
      when :completed
        status_badge_html(:green, "Подтверждён")
      when :submitted
        status_badge_html(:yellow, "Ожидает")
      when :in_progress
        status_badge_html(:blue, "В процессе")
      else
        status_badge_html(:gray, "Не начат")
      end
    end

    private

    def status_badge_html(color, text)
      css_classes = case color
      when :green
        "bg-green-100 text-green-800 dark:bg-green-900 dark:text-green-300"
      when :yellow
        "bg-yellow-100 text-yellow-800 dark:bg-yellow-900 dark:text-yellow-300"
      when :blue
        "bg-blue-100 text-blue-800 dark:bg-blue-900 dark:text-blue-300"
      else
        "bg-gray-100 text-gray-800 dark:bg-gray-700 dark:text-gray-300"
      end

      tag.span(class: "bg-#{color}-100 text-#{color}-800 text-xs font-medium px-2.5 py-0.5 rounded dark:bg-#{color}-900 dark:text-#{color}-300") do
        text
      end
      # Note: Re-implementing correctly with the classes string to avoid dynamic class issues with Tailwind scanning
      # But since I'm generating valid Tailwind classes, it should be fine if they are in safeguard list or just use full string logic.
      
      # Let's use the explicit string logic for safety
      content_tag(:span, text, class: "#{css_classes} text-xs font-medium px-2.5 py-0.5 rounded")
    end
  end
end
