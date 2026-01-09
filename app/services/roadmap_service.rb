class RoadmapService
  def initialize(roadmap, user: nil)
    @roadmap = roadmap
    @user = user
  end

  # Возвращает Hash c деревом разделов и навыков
  # Оптимизировано для избежания N+1
  def get_tree
    # Загружаем Топики с Навыками
    topics = @roadmap.topics.includes(:skills).order(:position)
    
    # Если есть юзер, загружаем его прогресс сразу для всей карты
    user_progress_map = {}
    if @user
      progresses = @user.user_progresses
                        .joins(skill: :topic)
                        .where(topics: { roadmap_id: @roadmap.id })
      
      # Создаем Hash: { skill_id => status }
      progresses.each do |p|
        user_progress_map[p.skill_id] = p.status
      end
    end

    # Собираем структуру
    topics.map do |topic|
      {
        title: topic.title,
        slug: topic.slug,
        skills: topic.skills.ordered.map do |skill|
          {
            id: skill.id,
            title: skill.title,
            key: skill.key,
            category: skill.category,
            status: user_progress_map[skill.id] || "not_started"
          }
        end
      }
    end
  end
end
