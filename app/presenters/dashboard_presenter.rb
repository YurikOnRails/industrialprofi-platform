# frozen_string_literal: true

# Presenter для подготовки данных dashboard
# Отделяет логику представления от контроллера и модели
class DashboardPresenter
  attr_reader :user

  def initialize(user)
    @user = user
    @stats_service = UserStatisticsService.new(user)
  end

  # Статистика для карточек (мемоизация)
  def stats
    @stats ||= @stats_service.dashboard_stats
  end

  # Активные роадмапы с eager loading (оптимизация N+1)
  def active_roadmaps(limit = 4)
    @active_roadmaps ||= user.active_roadmaps
                             .limit(limit)
                             .includes(topics: :skills)
  end

  # Последняя активность с предзагрузкой связей
  def recent_activities(limit = 10)
    @recent_activities ||= user.user_progresses
                               .where.not(status: :not_started)
                               .order(updated_at: :desc)
                               .limit(limit)
                               .includes(:skill)
  end

  # Основная организация пользователя
  def primary_organization
    @primary_organization ||= user.organizations.first
  end

  # Данные для конкретного роадмапа (с кешированием)
  def roadmap_data(roadmap)
    @roadmap_data ||= {}
    @roadmap_data[roadmap.id] ||= {
      progress_percentage: user.roadmap_progress(roadmap),
      completed_topics: user.completed_topics_in_roadmap(roadmap),
      total_topics: roadmap.topics.count
    }
  end

  # Проверка наличия данных
  def has_active_roadmaps?
    active_roadmaps.any?
  end

  def has_recent_activities?
    recent_activities.any?
  end
end
