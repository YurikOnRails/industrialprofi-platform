class CreatePositionRequirements < ActiveRecord::Migration[8.1]
  def change
    create_table :position_requirements do |t|
      t.string :position_name, null: false
      t.references :organization, null: false, foreign_key: true
      t.references :skill, null: false, foreign_key: true
      t.integer :required_level, default: 1, null: false
      t.boolean :mandatory, default: false, null: false

      t.timestamps
    end
    
    add_index :position_requirements, [:organization_id, :position_name]
    add_index :position_requirements, [:organization_id, :skill_id], unique: true
  end
end
