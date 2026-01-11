class FixPositionRequirementsUniqueIndex < ActiveRecord::Migration[8.1]
  def change
    # Удаляем неправильный индекс (organization_id, skill_id) - не позволял
    # одному навыку быть требованием для разных должностей
    remove_index :position_requirements, [ :organization_id, :skill_id ],
                 if_exists: true

    # Добавляем правильный уникальный индекс (position_id, skill_id)
    add_index :position_requirements, [ :position_id, :skill_id ],
              unique: true,
              name: "index_position_requirements_on_position_and_skill"
  end
end
