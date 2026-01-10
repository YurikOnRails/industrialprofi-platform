class RemoveSvgFilenameFromRoadmaps < ActiveRecord::Migration[8.1]
  def change
    # Удаляем поле svg_filename - теперь используем React Flow вместо SVG файлов
    remove_column :roadmaps, :svg_filename, :string if column_exists?(:roadmaps, :svg_filename)
  end
end
