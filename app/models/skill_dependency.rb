class SkillDependency < ApplicationRecord
  belongs_to :from_skill, class_name: "Skill"
  belongs_to :to_skill, class_name: "Skill"

  validates :from_skill_id, uniqueness: { scope: :to_skill_id }
  validates :kind, presence: true
end
