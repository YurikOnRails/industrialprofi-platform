class Topic < ApplicationRecord
  belongs_to :roadmap
  has_many :skills, -> { order(:position) }, dependent: :destroy
  has_many :user_progresses, dependent: :destroy
end
