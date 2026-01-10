# Контроллер для отображения интерактивной дорожной карты с React Flow
class RoadmapsController < ApplicationController
  # Разрешаем неавторизованный доступ к просмотру карт
  allow_unauthenticated_access only: [:catalog, :show]

  # GET /roadmaps/catalog - каталог всех дорожных карт
  def catalog
    roadmaps = Roadmap.includes(:topics, :skills).all
    
    render inertia: "Roadmaps/Catalog", props: {
      roadmaps: roadmaps.map { |r| roadmap_summary(r) }
    }
  end

  # GET /roadmaps/:slug - отображение конкретной дорожной карты
  def show
    roadmap = Roadmap.includes(
      skills: [:topic, :user_progresses], 
      topics: :skills, 
      skill_edges: [:source_skill, :target_skill]
    ).find_by!(slug: params[:slug])
    
    # Получаем прогресс текущего пользователя (если авторизован)
    user_progress = if authenticated?
      UserProgress.where(user: Current.user, skill_id: roadmap.all_skills.pluck(:id))
                   .index_by(&:skill_id)
                   .transform_values { |p| { status: p.status, completedAt: p.completed_at } }
    else
      {}
    end
    
    render inertia: "Roadmaps/Show", props: {
      roadmap: {
        id: roadmap.id,
        title: roadmap.title,
        description: roadmap.description,
        slug: roadmap.slug
      },
      graph: roadmap.to_react_flow_data,
      userProgress: user_progress,
      authenticated: authenticated?,
      highlightSkillKey: params[:skill] # Для глубоких ссылок
    }
  end

  # GET /roadmaps/:id/edit_layout - визуальный редактор позиций (только для админов)
  def edit_layout
    # Проверка прав доступа
    redirect_to root_path, alert: "Доступ запрещён" unless Current.user&.super_admin?
    
    roadmap = Roadmap.includes(:skills, :skill_edges).find(params[:id])
    
    render inertia: "Roadmaps/LayoutEditor", props: {
      roadmap: {
        id: roadmap.id,
        title: roadmap.title
      },
      graph: roadmap.to_react_flow_data
    }
  end

  # PATCH /roadmaps/:id/update_positions - сохранение позиций узлов
  def update_positions
    redirect_to root_path, alert: "Доступ запрещён" unless Current.user&.super_admin?
    
    roadmap = Roadmap.find(params[:id])
    positions = params[:positions] # { skill_key: { x: 100, y: 200 }, ... }
    
    Skill.transaction do
      positions.each do |skill_key, position|
        skill = roadmap.all_skills.find_by!(key: skill_key)
        skill.update!(position_data: position)
      end
    end
    
    head :ok
  rescue => e
    render json: { error: e.message }, status: :unprocessable_entity
  end

  private

  def roadmap_summary(roadmap)
    {
      id: roadmap.id,
      title: roadmap.title,
      slug: roadmap.slug,
      description: roadmap.description,
      skillsCount: roadmap.all_skills.count,
      topicsCount: roadmap.topics.count
    }
  end
end
