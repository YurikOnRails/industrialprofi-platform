# frozen_string_literal: true

class ApplicationComponent < ViewComponent::Base
  include ApplicationHelper
  
  # Helper for conditional classes (like class_names in Rails 6.1+)
  # Though standard in Rails now, good to have explicit access if needed, 
  # but ViewComponent::Base delegates to view_context usually.

  def initialize(**args)
    args.each do |key, value|
      instance_variable_set("@#{key}", value)
    end
  end
end
