class LsdGoal < ApplicationRecord
  # Association with LsdUser model
  belongs_to :lsd_user

  has_many :lsd_decisionmatchgoals, dependent: :destroy

  # Enum definition for goal progress
  # enum g_goalprogress: { not_started: "not_started", in_progress: "in_progress", completed: "completed" }, _prefix: true

  # Validations
  validates :g_goals, presence: true

  # Count records: returns the number of goals for the user
  def self.countrecords(userid)
    where(lsd_user_id: userid).count
  end

  # Retrieve user information for presenting a resume
  def self.getresumerecord(userid)
    where(lsd_user_id: userid)
      .select(:id, :g_goals, :g_goalprogress)
      .first
  end

  # Retrieve all user goal information
  def self.listAll(userid)
    where(lsd_user_id: userid)
      .order(g_importance: :asc)
  end
end
