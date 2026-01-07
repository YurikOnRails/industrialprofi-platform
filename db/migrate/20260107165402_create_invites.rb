class CreateInvites < ActiveRecord::Migration[8.0]
  def change
    create_table :invites do |t|
      t.string :email
      t.string :token
      t.references :organization, null: false, foreign_key: true
      t.integer :role
      t.datetime :accepted_at

      t.timestamps
    end
  end
end
