class DropSkillEdges < ActiveRecord::Migration[8.1]
  def change
    drop_table :skill_edges
  end
end
