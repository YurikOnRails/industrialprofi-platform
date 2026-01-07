class Topic < ApplicationRecord
  belongs_to :roadmap
  has_many :user_progresses, dependent: :destroy
end
