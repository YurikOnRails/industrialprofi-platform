class RenamePermitToCertificate < ActiveRecord::Migration[8.1]
  def change
    # Rename columns in user_progresses
    rename_column :user_progresses, :permit_expiry_date, :certificate_expiry_date
    rename_column :user_progresses, :permit_number, :certificate_number

    # Rename column in skill_categories
    rename_column :skill_categories, :is_safety_permit, :is_certificate
  end
end
