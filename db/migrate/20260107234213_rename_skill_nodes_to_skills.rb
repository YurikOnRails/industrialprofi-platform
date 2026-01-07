class RenameSkillNodesToSkills < ActiveRecord::Migration[8.0]
  def change
    # Переименовываем таблицу skill_nodes → skills
    rename_table :skill_nodes, :skills
    
    # Добавляем недостающие поля для расширенного функционала
    add_column :skills, :category, :string  # Категория: basics, protocols, ide, etc.
    add_column :skills, :difficulty, :integer, default: 1  # Сложность: 1-5
    add_column :skills, :estimated_hours, :integer  # Примерное время изучения в часах
    
    # Добавляем индексы
    add_index :skills, :category
  end
end
