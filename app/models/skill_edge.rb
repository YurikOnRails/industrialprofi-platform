# Модель для связей между навыками (рёбра графа)
# Представляет направленный граф зависимостей навыков в roadmap
class SkillEdge < ApplicationRecord
  # === АССОЦИАЦИИ ===
  belongs_to :source_skill, class_name: "Skill"
  belongs_to :target_skill, class_name: "Skill"
  belongs_to :roadmap
  
  # === ВАЛИДАЦИИ ===
  validates :source_skill_id, uniqueness: { 
    scope: :target_skill_id, 
    message: "уже имеет связь с целевым навыком" 
  }
  validate :prevent_self_reference
  validate :skills_belong_to_same_roadmap
  
  # === ТИПЫ СВЯЗЕЙ ===
  # prerequisite - обязательный пререквизит (нужно изучить source перед target)
  # related - связанный навык (рекомендуется изучить вместе)
  # optional - опциональная связь (можно изучить для расширения знаний)
  EDGE_TYPES = %w[prerequisite related optional].freeze
  
  validates :edge_type, presence: true, inclusion: { 
    in: EDGE_TYPES,
    message: "%{value} не является допустимым типом связи" 
  }
  
  # === RANSACK CONFIGURATION ===
  def self.ransackable_attributes(auth_object = nil)
    ["id", "source_skill_id", "target_skill_id", "roadmap_id", "edge_type", "created_at", "updated_at"]
  end
  
  def self.ransackable_associations(auth_object = nil)
    ["source_skill", "target_skill", "roadmap"]
  end
  
  # === МЕТОДЫ ===
  
  # Конвертация в формат React Flow edge
  def to_react_flow_edge
    {
      id: "edge-#{id}",
      source: source_skill.key,
      target: target_skill.key,
      type: edge_type,
      animated: edge_type == "prerequisite",
      label: edge_label,
      style: edge_style
    }
  end
  
  # Читаемое описание связи
  def description
    "#{source_skill.title} → #{target_skill.title} (#{edge_type})"
  end
  
  private
  
  def prevent_self_reference
    if source_skill_id == target_skill_id
      errors.add(:target_skill_id, "навык не может ссылаться на самого себя")
    end
  end
  
  def skills_belong_to_same_roadmap
    return unless source_skill && target_skill && roadmap
    
    # Проверяем, что оба навыка принадлежат указанному roadmap
    # (через прямую связь или через topic)
    source_roadmap = source_skill.roadmap || source_skill.topic&.roadmap
    target_roadmap = target_skill.roadmap || target_skill.topic&.roadmap
    
    if source_roadmap != roadmap || target_roadmap != roadmap
      errors.add(:base, "оба навыка должны принадлежать одному roadmap")
    end
  end
  
  def edge_label
    case edge_type
    when "prerequisite" then "требуется"
    when "related" then "связанно"
    when "optional" then "опционально"
    end
  end
  
  def edge_style
    case edge_type
    when "prerequisite"
      { strokeWidth: 2, stroke: "#3b82f6" }
    when "related"
      { strokeWidth: 1, stroke: "#10b981", strokeDasharray: "5,5" }
    when "optional"
      { strokeWidth: 1, stroke: "#6b7280", strokeDasharray: "2,2" }
    end
  end
end
