# Контроллер для отображения интерактивной дорожной карты программиста ПЛК
class RoadmapsController < ApplicationController
  # Разрешаем неавторизованный доступ к просмотру карты
  allow_unauthenticated_access
  
  # GET /roadmaps
  # Каталог всех дорожных карт (выбор профессии)
  def catalog
    # Здесь можно добавить логику для загрузки доступных карт из БД
    # Пока статический контент
  end
  
  # GET /plc-developer
  # Отображает основную страницу с SVG-картой для ПЛК программиста
  def index
    # Загружаем все навыки для передачи в JS
    @skill_nodes = Skill.all
  end
  
  # GET /plc-developer/skills/:key
  # Возвращает детальную информацию о конкретном навыке через Turbo Frame
  def show
    # Ищем навык по ключу (например 'modbus')
    @skill_node = SkillNode.find_by!(key: params[:key])
    
    # Рендерим только паршел для Turbo Frame (без layout)
    render partial: 'skill_details', locals: { skill: @skill_node }
  rescue ActiveRecord::RecordNotFound
    # Если навык не найден, показываем заглушку
    render partial: 'skill_not_found', status: :not_found
  end
end
