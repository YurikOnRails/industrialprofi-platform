class UserProgress < ApplicationRecord
  belongs_to :user
  belongs_to :topic
  belongs_to :verifier, class_name: "User", foreign_key: "verified_by", optional: true

  enum :status, { not_started: 0, in_progress: 1, submitted: 2, completed: 3 }
end
