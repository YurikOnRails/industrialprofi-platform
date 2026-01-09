class DropSkillNodes < ActiveRecord::Migration[8.1]
  def change
    drop_table :skill_nodes, if_exists: true do |t|
      t.string :key, null: false
      t.string :title, null: false
      t.timestamps
    end
  end
end
