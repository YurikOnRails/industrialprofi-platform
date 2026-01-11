class RenameCertificateFieldsToPermit < ActiveRecord::Migration[8.1]
  def change
    rename_column :user_progresses, :certificate_expiry_date, :permit_expiry_date
    rename_column :user_progresses, :certificate_number, :permit_number
  end
end
