# frozen_string_literal: true

module Layout
  class SidebarNavComponent < ApplicationComponent
    def initialize(mobile: false)
      @mobile = mobile
    end

    def link_data
      mobile_close = @mobile ? { action: "click->mobile-menu#close" } : {}
      turbo_top = { turbo_frame: "_top" }
      mobile_close.merge(turbo_top)
    end
    
    def nav_link(path, icon_path_d1, icon_path_d2 = nil, label:, active: false)
       # Optimization: Logic to render individual link could be here or in view
       # For now, let's keep view similar to partial as it's readable
    end
    
    # Helper to check if route starts with path for active state
    def active_class(path, exact: false)
      is_active = exact ? current_page?(path) : request.path.start_with?(path)
      is_active ? 'bg-gray-100 dark:bg-gray-700' : ''
    end
  end
end
