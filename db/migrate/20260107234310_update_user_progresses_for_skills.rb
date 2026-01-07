class UpdateUserProgressesForSkills < ActiveRecord::Migration[8.0]
  def change
    # Удаляем связь с topics (старая система)
    remove_reference :user_progresses, :topic, foreign_key: true
    
    # Добавляем связь со skills (новая система)
    add_reference :user_progresses, :skill, null: false, foreign_key: true
    
    # Добавляем новые поля для расширенного функционала
    add_column :user_progresses, :completed_at, :datetime  # Когда отметил как изученное
    add_column :user_progresses, :verified_at, :datetime   # Когда админ подтвердил
    add_column :user_progresses, :notes, :text             # Заметки пользователя
    
    # Переименовываем verified_by для ясности (уже есть, но улучшаем)
    # verified_by уже существует как integer, нужно сделать foreign_key
    add_foreign_key :user_progresses, :users, column: :verified_by
    
    # Добавляем индекс для быстрого поиска
    add_index :user_progresses, [:user_id, :skill_id], unique: true
    add_index :user_progresses, :status
  end
end
