class AddResourcesToSkills < ActiveRecord::Migration[8.1]
  def change
    add_column :skills, :resources, :json
  end
end
