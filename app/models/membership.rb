class Membership < ApplicationRecord
  belongs_to :user
  belongs_to :organization

  enum :role, { owner: 0, admin: 1, employee: 2 }
end
