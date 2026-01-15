module ApplicationHelper
  # Wrapper for Heroicons or custom icons
  def icon(name, options = {})
    classes = options[:class] || "size-5"
    variant = options[:variant] || :outline
    
    # Using heroicon helper from the gem if available
    # heroicon gem v1.0.0 returns raw SVG, we need to add class to it
    if defined?(heroicon)
      svg = heroicon(name, variant: variant)
      # Add class attribute to the SVG tag
      svg.gsub('<svg', "<svg class=\"#{classes}\"").html_safe
    else
      # Simple fallback if gem is missing
      tag.span(name, class: classes) 
    end
  end
end
