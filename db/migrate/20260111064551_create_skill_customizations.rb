class CreateSkillCustomizations < ActiveRecord::Migration[8.1]
  def change
    create_table :skill_customizations do |t|
      t.references :organization, null: false, foreign_key: true
      t.references :skill, null: false, foreign_key: true
      t.text :comment
      t.integer :custom_frequency

      t.timestamps
    end
  end
end
