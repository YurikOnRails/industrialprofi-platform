class AddTopicIdToSkills < ActiveRecord::Migration[8.1]
  def change
    add_reference :skills, :topic, null: true, foreign_key: true
  end
end
