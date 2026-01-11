class Organization < ApplicationRecord
  has_many :memberships, dependent: :destroy
  has_many :invites, dependent: :destroy
  has_many :users, through: :memberships
  has_many :positions, dependent: :destroy
  has_many :position_requirements, dependent: :destroy
  has_many :skill_customizations, dependent: :destroy

  # Разрешенные атрибуты для поиска через Ransack
  def self.ransackable_attributes(auth_object = nil)
    [ "id", "name", "inn", "tier", "created_at", "updated_at" ]
  end

  def self.ransackable_associations(auth_object = nil)
    [ "users", "memberships", "invites" ]
  end
end
