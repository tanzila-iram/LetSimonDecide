class LsdGoal < ApplicationRecord
  # Association with LsdUser model
  belongs_to :lsd_user, class_name: "LsdUser", foreign_key: "lsd_users_id"

  has_many :lsd_decisionmatchgoals, dependent: :destroy, foreign_key: "lsd_goals_id"

  # Enum definition for goal progress
  # enum g_goalprogress: { not_started: "not_started", in_progress: "in_progress", completed: "completed" }, _prefix: true

  # Validations
  validates :g_goals, presence: true
  validates :g_goalprogress, presence: true

  # Count records: returns the number of goals for the user
  def self.count_records(userid)
    where(lsd_users_id: userid).count
  end

  # Retrieve user information for presenting a resume
  def self.getresume_record(user_id)
    where(lsd_users_id: user_id)  # Use the correct column name
  end

  # Retrieve all user goal information
  def self.list_all(userid)
    where(lsd_users_id: userid)
      .order(g_importance: :asc)
  end
end
