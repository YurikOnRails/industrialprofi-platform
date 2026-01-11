class AddUserProfileFields < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :first_name, :string
    add_column :users, :last_name, :string
    add_reference :users, :position, foreign_key: true, index: true
  end
end
