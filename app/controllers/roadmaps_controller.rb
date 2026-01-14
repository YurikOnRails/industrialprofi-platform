# frozen_string_literal: true

# Контроллер дорожных карт профессий
# Использует GraphBuilder для генерации JSON → Cytoscape.js
class RoadmapsController < ApplicationController
  # Разрешаем неавторизованный доступ к просмотру карт
  allow_unauthenticated_access

  # GET /roadmaps
  # Каталог всех дорожных карт (выбор профессии)
  def catalog
    expires_in 5.minutes, public: true
    @roadmaps = Roadmap.all.order(:title)
  end

  # GET /roadmaps/:profession_id
  # Интерактивная дорожная карта профессии (Cytoscape.js)
  def show_profession
    @profession_id = params[:profession_id]
    @roadmap = Roadmap.find_by!(slug: @profession_id)

    # Используем GraphBuilder для генерации JSON
    @graph_data = Roadmaps::GraphBuilder.new(Current.user, @roadmap).call
    @use_cytoscape = @graph_data.present?

    expires_in 5.minutes, public: Current.user.blank?
  rescue ActiveRecord::RecordNotFound
    # Карта не найдена — показываем заглушку
    @roadmap = nil
    @profession_title = @profession_id.humanize.titleize
    render :not_found, status: :not_found
  end

  # GET /skills/:id/preview
  # Детали навыка для Turbo Frame sidebar
  def preview
    @skill = Skill.find(params[:id])
    @user_progress = Current.user&.user_progresses&.find_by(skill_id: @skill.id)

    render partial: "skill_preview", locals: { skill: @skill, user_progress: @user_progress }
  rescue ActiveRecord::RecordNotFound
    render partial: "skill_not_found", status: :not_found
  end
end
