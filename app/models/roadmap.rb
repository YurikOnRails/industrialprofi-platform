class Roadmap < ApplicationRecord
  has_many :topics, -> { order(:position) }, dependent: :destroy
end
