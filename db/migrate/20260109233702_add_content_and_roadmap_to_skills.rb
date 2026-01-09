class AddContentAndRoadmapToSkills < ActiveRecord::Migration[8.1]
  def change
    # Поле для хранения Markdown описания навыка
    add_column :skills, :content, :text
    
    # Поле для прямой связи навыка с roadmap (опционально, т.к. некоторые навыки связаны через topics)
    add_reference :skills, :roadmap, null: true, foreign_key: true, index: true
  end
end
