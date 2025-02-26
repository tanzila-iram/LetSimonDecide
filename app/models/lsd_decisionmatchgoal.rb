class LsdDecisionmatchgoal < ApplicationRecord
  # Associations
  belongs_to :lsd_goal, class_name:"LsdGoal", foreign_key: "lsd_goals_id"
  belongs_to :lsd_decision

  validates :dmg_alternativesmatch, presence: true
  # Class Methods

  # Check if the goals match information exists for a decision (returns 1 if exists, 0 otherwise)
  def self.existrecord_fordecision?(decision_id)
    for_decision(decision_id).exists? ? 1 : 0
  end

  # Return the count of goal match records for a decision
  def self.count_records(decision_id)
    for_decision(decision_id).count
  end

  # List all goal match records for a decision
  def self.list_all(decision_id)
    for_decision(decision_id)
  end

  # Fetch match alternatives-goals for a specific goal and decision
  def self.getMatch(goal_id, decision_id)
    for_goal_and_decision(goal_id, decision_id).pluck(:dmg_alternativesmatch).first
  end

  # Update the match alternatives-goals for a specific goal and decision
  def self.updateGoalMatch(match, goal_id, decision_id)
    for_goal_and_decision(goal_id, decision_id).update_all(dmg_alternativesmatch: match)
  end
end
