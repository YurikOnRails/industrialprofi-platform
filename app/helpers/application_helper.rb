module ApplicationHelper
  # Wrapper for Heroicons or custom icons
  def icon(name, options = {})
    classes = options.delete(:class) || "size-5"
    variant = options.delete(:variant) || :outline
    
    # Using heroicon helper from the gem if available, or fallback
    if defined?(heroicon)
      heroicon(name, options.merge(class: classes, variant: variant))
    else
      # Simple fallback if gem is missing (logic can be expanded)
      tag.span(name, class: classes) 
    end
  end
end
