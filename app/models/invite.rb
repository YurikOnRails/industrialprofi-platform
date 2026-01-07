class Invite < ApplicationRecord
  belongs_to :organization

  enum :role, { owner: 0, admin: 1, employee: 2 }
end
