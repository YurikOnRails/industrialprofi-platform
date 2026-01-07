class CreateRoadmaps < ActiveRecord::Migration[8.0]
  def change
    create_table :roadmaps do |t|
      t.string :title
      t.string :slug
      t.string :svg_filename
      t.text :description

      t.timestamps
    end
  end
end
