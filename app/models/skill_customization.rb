  belongs_to :organization
  belongs_to :skill

  validates :skill_id, uniqueness: { scope: :organization_id, message: "уже имеет настройки для этой организации" }
  validates :custom_frequency, numericality: { only_integer: true, greater_than: 0 }, allow_nil: true
