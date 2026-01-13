# frozen_string_literal: true

# Сервис для импорта дорожных карт из YAML файлов в базу данных
#
# Использование:
#   Roadmaps::YamlImporter.new('data/roadmaps/automation-engineer.yaml').import!
#
# Или через Rake task:
#   rails roadmaps:import
#
module Roadmaps
  class YamlImporter
    attr_reader :file_path, :data, :errors

    def initialize(file_path)
      @file_path = file_path
      @data = YAML.load_file(file_path, permitted_classes: [ Date, Time, Symbol ])
      @errors = []
      @skills_map = {}
    end

    def import!
      Rails.logger.info "📥 Импортирую: #{File.basename(file_path)}"

      ActiveRecord::Base.transaction do
        roadmap = find_or_create_roadmap
        categories = create_categories
        create_skills(roadmap, categories)
        create_dependencies
      end

      if errors.empty?
        Rails.logger.info "   ✅ Успешно импортировано"
        { success: true, errors: [] }
      else
        Rails.logger.error "   ❌ Ошибки: #{errors.join(', ')}"
        { success: false, errors: errors }
      end
    rescue => e
      Rails.logger.error "   ❌ Критическая ошибка: #{e.message}"
      { success: false, errors: [ e.message ] }
    end

    private

    def find_or_create_roadmap
      meta = data["meta"] || {}
      slug = meta["slug"] || File.basename(file_path, ".yaml")

      Roadmap.find_or_initialize_by(slug: slug).tap do |r|
        r.title = meta["title"] || slug.titleize
        r.description = meta["description"]
        r.save!
        Rails.logger.info "   📋 Roadmap: #{r.title}"
      end
    end

    def create_categories
      return {} unless data["categories"]

      data["categories"].each_with_object({}) do |cat_data, hash|
        category = SkillCategory.find_or_initialize_by(slug: cat_data["id"])
        category.assign_attributes(
          name: cat_data["title"],
          color: cat_data["color"],
          position: cat_data["position"] || 0
        )
        category.save!
        hash[cat_data["id"]] = category
        Rails.logger.info "   📁 Категория: #{category.name}"
      end
    end

    def create_skills(roadmap, categories)
      return unless data["skills"]

      data["skills"].each_with_index do |skill_data, index|
        skill = Skill.find_or_initialize_by(key: skill_data["id"])

        skill.assign_attributes(
          title: skill_data["title"],
          description: skill_data["description"],
          difficulty: skill_data["difficulty"] || 3,
          estimated_hours: skill_data["estimated_hours"],
          roadmap_id: roadmap.id,
          skill_category: categories[skill_data["category"]],
          category: skill_data["category"],
          position: index,
          resources: skill_data["resources"] || []
        )

        skill.save!
        @skills_map[skill_data["id"]] = skill
        Rails.logger.info "   🎯 Навык: #{skill.title}"
      end
    end

    def create_dependencies
      return unless data["skills"]

      data["skills"].each do |skill_data|
        next unless skill_data["depends_on"]

        skill = @skills_map[skill_data["id"]]
        next unless skill

        skill_data["depends_on"].each do |dep_id|
          from_skill = @skills_map[dep_id]
          next unless from_skill

          SkillDependency.find_or_create_by!(
            from_skill: from_skill,
            to_skill: skill,
            kind: "required"
          )
          Rails.logger.info "   🔗 Зависимость: #{from_skill.title} → #{skill.title}"
        end
      end
    end
  end
end
