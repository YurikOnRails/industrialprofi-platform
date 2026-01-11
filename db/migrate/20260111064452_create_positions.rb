class CreatePositions < ActiveRecord::Migration[8.1]
  def up
    create_table :positions do |t|
      t.references :organization, null: false, foreign_key: true
      t.string :name, null: false
      t.timestamps
    end

    add_reference :position_requirements, :position, foreign_key: true

    # Migrate data
    PositionRequirement.all.each do |req|
      position = Position.find_or_create_by!(
        organization_id: req.organization_id,
        name: req.position_name
      )
      req.update_column(:position_id, position.id)
    end

    change_column_null :position_requirements, :position_id, false
    remove_column :position_requirements, :position_name
  end

  def down
    add_column :position_requirements, :position_name, :string
    
    PositionRequirement.find_each do |req|
      req.update_column(:position_name, req.position.name)
    end

    change_column_null :position_requirements, :position_name, false
    remove_reference :position_requirements, :position
    drop_table :positions
  end
end
