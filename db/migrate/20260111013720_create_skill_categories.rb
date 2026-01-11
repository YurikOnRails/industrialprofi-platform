class CreateSkillCategories < ActiveRecord::Migration[8.1]
  def change
    create_table :skill_categories do |t|
      t.string :name, null: false
      t.string :slug, null: false
      t.text :description
      t.integer :position, default: 0
      t.string :icon
      t.string :color

      t.timestamps
    end
    
    add_index :skill_categories, :slug, unique: true
    add_index :skill_categories, :position
    
    # Добавляем связь к существующей таблице skills
    add_reference :skills, :skill_category, foreign_key: true, index: true
  end
end
