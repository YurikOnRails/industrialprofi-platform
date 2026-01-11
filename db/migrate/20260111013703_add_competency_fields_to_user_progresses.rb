class AddCompetencyFieldsToUserProgresses < ActiveRecord::Migration[8.1]
  def change
    add_column :user_progresses, :competency_level, :integer, default: 0, null: false
    add_column :user_progresses, :certificate_expiry_date, :date
    add_column :user_progresses, :certificate_number, :string
    add_column :user_progresses, :required_for_position, :boolean, default: false, null: false
    
    # Индексы для оптимизации запросов
    add_index :user_progresses, :competency_level
    add_index :user_progresses, :certificate_expiry_date
    add_index :user_progresses, :required_for_position
  end
end
