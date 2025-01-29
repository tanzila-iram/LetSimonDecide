class LsdGoal < ApplicationRecord
  # Association with LsdUser model
  belongs_to :lsd_user, class_name: 'LsdUser', foreign_key: 'lsd_users_id'

  has_many :lsd_decisionmatchgoals, dependent: :destroy

  # Enum definition for goal progress
  # enum g_goalprogress: { not_started: "not_started", in_progress: "in_progress", completed: "completed" }, _prefix: true

  # Validations
  validates :g_goals, presence: true

  # Count records: returns the number of goals for the user
  def self.count_records(userid)
    where(lsd_users_id: userid).count
  end

  # Retrieve user information for presenting a resume
  def self.getresume_record(userid)
    where(lsd_users_id: userid)
      .select(:id, :g_goals, :g_goalprogress)
      .first
  end

  # Retrieve all user goal information
  def self.list_all(userid)
    where(lsd_users_id: userid)
      .order(g_importance: :asc)
  end
end
