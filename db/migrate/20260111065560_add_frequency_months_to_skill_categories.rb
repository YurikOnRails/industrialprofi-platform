class AddFrequencyMonthsToSkillCategories < ActiveRecord::Migration[8.1]
  def change
    add_column :skill_categories, :frequency_months, :integer, default: 12
  end
end
