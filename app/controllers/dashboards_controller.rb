class DashboardsController < ApplicationController
  def show
    @user = Current.user
    
    # Статистика для карточек
    @completed_skills_count = @user.completed_skills_count
    @pending_verification_count = @user.pending_verification_count
    @average_difficulty = @user.average_skill_difficulty
    
    # Активные роадмапы с прогрессом
    @active_roadmaps = @user.active_roadmaps.limit(4)
    
    # Последняя активность
    @recent_activities = @user.recent_activities(10)
    
    # Информация об организации
    @organization = @user.organizations.first
  end
end

