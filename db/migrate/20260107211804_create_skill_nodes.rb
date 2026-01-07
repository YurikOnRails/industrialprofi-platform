class CreateSkillNodes < ActiveRecord::Migration[8.1]
  def change
    create_table :skill_nodes do |t|
      t.string :key, null: false              # Уникальный ключ для связи с элементами SVG (например 'modbus')
      t.string :title, null: false            # Название навыка (например 'Modbus RTU/TCP')
      t.json :position_data                   # Опционально: дополнительные данные о позиции или метаданные

      t.timestamps
    end
    
    # Добавляем индекс для быстрого поиска по ключу
    add_index :skill_nodes, :key, unique: true
  end
end
