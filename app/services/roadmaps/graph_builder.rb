# frozen_string_literal: true

# Сервис для построения графа дорожной карты (Roadmap) в формате Cytoscape.js
# 
# Вход:
#   - user: текущий пользователь (или nil для гостя)
#   - roadmap: объект Roadmap
#
# Выход:
#   Hash { nodes: [], edges: [] } готовый для JSON сериализации и передачи в Cytoscape.js
#
# Пример использования:
#   graph_data = Roadmaps::GraphBuilder.new(current_user, roadmap).call
#   # => { nodes: [...], edges: [...] }
#
module Roadmaps
  class GraphBuilder
    # Статусы узлов для стилизации в Cytoscape
    # verified  - подтверждено администратором (зеленый)
    # pending   - отправлено на проверку (желтый)
    # locked    - заблокировано (пререквизиты не сданы, серый)
    # default   - доступно для изучения (белый)
    SKILL_STATUSES = %w[verified pending locked default].freeze

    def initialize(user, roadmap)
      @user = user
      @roadmap = roadmap
    end

    def call
      load_data
      {
        nodes: build_nodes,
        edges: build_edges
      }
    end

    private

    attr_reader :user, :roadmap, :skills, :user_progresses_map, :dependencies, :completed_skill_ids

    # Загружаем все необходимые данные пакетно, чтобы избежать N+1
    def load_data
      # Загружаем навыки для данной дорожной карты с предзагрузкой связей
      @skills = Skill.where(roadmap_id: roadmap.id)
                     .includes(:skill_category, :prerequisite_skills)
                     .order(:position)

      skill_ids = @skills.pluck(:id)

      # Загружаем прогресс пользователя (если авторизован)
      @user_progresses_map = if user
        UserProgress.where(user: user, skill_id: skill_ids).index_by(&:skill_id)
      else
        {}
      end

      # Загружаем зависимости между навыками
      @dependencies = SkillDependency.where(from_skill_id: skill_ids)
                                      .or(SkillDependency.where(to_skill_id: skill_ids))

      # Собираем ID завершенных навыков для проверки locked-статуса
      @completed_skill_ids = user_progresses_map.values
                              .select { |p| p.completed? && p.verified_by.present? }
                              .map(&:skill_id)
                              .to_set
    end

    # Строим узлы графа: категории (parent nodes) и навыки (child nodes)
    def build_nodes
      nodes = []
      categories_added = Set.new

      skills.each do |skill|
        # Добавляем категорию как parent node (если ещё не добавлена)
        if skill.skill_category && !categories_added.include?(skill.skill_category.id)
          nodes << build_category_node(skill.skill_category)
          categories_added << skill.skill_category.id
        end

        # Добавляем навык как child node
        nodes << build_skill_node(skill)
      end

      nodes
    end

    # Строим узел категории (группирующий parent node)
    def build_category_node(category)
      {
        data: {
          id: "cat-#{category.id}",
          label: category.name,
          type: "category",
          color: category.color || "#6366f1" # Indigo по умолчанию
        }
      }
    end

    # Строим узел навыка с вычисленным статусом
    def build_skill_node(skill)
      status = compute_skill_status(skill)
      parent_id = skill.skill_category ? "cat-#{skill.skill_category.id}" : nil

      {
        data: {
          id: "skill-#{skill.id}",
          label: skill.title,
          type: "skill",
          status: status,
          parent: parent_id,
          skillId: skill.id,
          key: skill.key,
          difficulty: skill.difficulty,
          estimatedHours: skill.estimated_hours
        }
      }
    end

    # Вычисляем статус навыка на основе прогресса пользователя
    def compute_skill_status(skill)
      progress = user_progresses_map[skill.id]

      if progress
        # Есть запись о прогрессе
        if progress.completed? && progress.verified_by.present?
          "verified"
        elsif progress.submitted?
          "pending"
        else
          # in_progress или not_started — проверяем пререквизиты
          check_prerequisites(skill) ? "default" : "locked"
        end
      else
        # Нет записи о прогрессе — проверяем пререквизиты
        check_prerequisites(skill) ? "default" : "locked"
      end
    end

    # Проверяем, выполнены ли все пререквизиты для навыка
    def check_prerequisites(skill)
      prereq_ids = skill.prerequisite_skills.map(&:id)
      return true if prereq_ids.empty?

      # Все пререквизиты должны быть в списке завершенных
      prereq_ids.all? { |id| completed_skill_ids.include?(id) }
    end

    # Строим рёбра графа на основе зависимостей
    def build_edges
      skill_ids_in_roadmap = skills.map(&:id).to_set

      dependencies
        .select { |d| skill_ids_in_roadmap.include?(d.from_skill_id) && skill_ids_in_roadmap.include?(d.to_skill_id) }
        .map do |dep|
          {
            data: {
              id: "edge-#{dep.id}",
              source: "skill-#{dep.from_skill_id}",
              target: "skill-#{dep.to_skill_id}",
              kind: dep.kind # "required" или "recommended"
            }
          }
        end
    end
  end
end
