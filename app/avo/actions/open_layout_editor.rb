# Avo Action для открытия визуального редактора позиций
class Avo::Actions::OpenLayoutEditor < Avo::BaseAction
  self.name = "Расположить узлы визуально"
  self.message = "Открыть визуальный редактор для настройки позиций навыков"
  self.standalone = true
  
  # Действие доступно для одной roadmap
  def handle(query:, fields:, current_user:, resource:, **args)
    roadmap = query.first
    
    if roadmap
      # Открываем визуальный редактор в новой вкладке
      redirect_to edit_layout_roadmap_path(roadmap), allow_other_host: false
      
      succeed "Открыт редактор для roadmap: #{roadmap.title}"
    else
      error "Roadmap не найден"
    end
  end
end
