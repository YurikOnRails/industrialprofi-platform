class CreateTopics < ActiveRecord::Migration[8.0]
  def change
    create_table :topics do |t|
      t.string :title
      t.string :slug
      t.references :roadmap, null: false, foreign_key: true
      t.integer :position
      t.text :content

      t.timestamps
    end
  end
end
