class CreateSkillEdges < ActiveRecord::Migration[8.1]
  def change
    create_table :skill_edges do |t|
      # Связь от одного навыка к другому (направленный граф)
      t.references :source_skill, null: false, foreign_key: { to_table: :skills }, index: true
      t.references :target_skill, null: false, foreign_key: { to_table: :skills }, index: true
      t.references :roadmap, null: false, foreign_key: true, index: true
      
      # Тип связи: prerequisite (обязательный пререквизит), related (связанный навык), optional (опциональная связь)
      t.string :edge_type, default: "prerequisite", null: false

      t.timestamps
    end
    
    # Уникальность пары source-target (предотвращает дублирующиеся связи)
    add_index :skill_edges, [:source_skill_id, :target_skill_id], unique: true, name: "index_skill_edges_on_source_and_target"
  end
end
