class LsdDecisionmatchgoal < ApplicationRecord
  # Associations
  belongs_to :lsd_goal, class_name:"LsdGoal", foreign_key: "lsd_goals_id"
  belongs_to :lsd_decision, class_name: "LsdDecision", foreign_key: "lsd_decisions_id"


  validates :dmg_alternativesmatch, presence: true
  # Class Methods

   # Return 1 if the goals match information exists for a decision, otherwise return 0
  def self.existrecord_fordecision(decision_id)
    exists?(lsd_decisions_id: decision_id) ? 1 : 0
  end

  # Return count of records if user information is created, otherwise return 0
  def self.count_records(decision_id)
    where(lsd_decisions_id: decision_id).count
  end

  # Return all matching records for a given decision ID
  def self.list_all(decision_id)
    where(lsd_decisions_id: decision_id)
  end

  # Retrieve dmg_alternativesmatch for a specific goal and decision
  def self.getMatch(goal_id, decision_id)
    where(lsd_decisions_id: decision_id, lsd_goals_id: goal_id)
      .pluck(:dmg_alternativesmatch)
      .first
  end

  # Update the match alternatives-goals
  def self.updateGoalMatch(match, goal_id, decision_id)
    where(lsd_goals_id: goal_id, lsd_decisions_id: decision_id)
      .update_all(dmg_alternativesmatch: match)
  end
end
