class Roadmap < ApplicationRecord
  has_many :topics, dependent: :destroy
end
