class LsdDecisionmatchsituation < ApplicationRecord
  belongs_to :lsd_currentsituation, foreign_key: "lsd_currentsituations_id"
  belongs_to :lsd_decision, class_name: "LsdDecision", foreign_key: "lsd_decisions_id"

  validates :dms_alternativesmatch, presence: true
  # Return 1 if the personality match information is created for a decision, otherwise 0
  def self.existrecord_fordecision(decision_id)
    exists?(lsd_decisions_id: decision_id) ? 1 : 0
  end

  # Count records for a given decision ID
  def self.count_records(decision_id)
    where(lsd_decisions_id: decision_id).count
  end

  # List all records for a given decision ID
  def self.list_all(decision_id)
    where(lsd_decisions_id: decision_id)
  end

  # Retrieve match for a goal and decision
  def self.getMatch(goal, decision_id)
    find_by(lsd_currentsituations_id: goal, lsd_decisions_id: decision_id)&.dms_alternativesmatch
  end

  # Update the match alternatives for a situation and decision
  def self.updateSituationMatch(match, situation, decision)
    where(lsd_currentsituations_id: situation, lsd_decisions_id: decision).update_all(dms_alternativesmatch: match)
  end
end
