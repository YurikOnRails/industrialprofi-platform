class Position < ApplicationRecord
  belongs_to :organization
  has_many :position_requirements, dependent: :destroy
  has_many :skills, through: :position_requirements

  validates :name, presence: true, uniqueness: { scope: :organization_id }

  def to_s
    name
  end
end
