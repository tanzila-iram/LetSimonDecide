class LsdDecisionpointofview < ApplicationRecord
  # Associations
  belongs_to :decision, class_name: "LsdDecision", foreign_key: :lsd_decisions_id
  belongs_to :alternative, class_name: "LsdDecisionalternative", foreign_key: "lsd_decisionalternatives_id"
  belongs_to :lsd_decisionalternative, class_name: "LsdDecisionalternative", foreign_key: "lsd_decisionalternatives_id"

  # Validations
  validates :lsd_decisionalternatives_id, presence: true
  validates :lsd_decisions_id, presence: true

  # Class Methods

  # Check if a record exists for a given decision and alternative
  def self.existrecord(decision_id, alternative_id)
    exists?(lsd_decisions_id: decision_id, lsd_decisionalternatives_id: alternative_id) ? 1 : 0
  end

  # Count the number of point-of-view records for a specific decision
  def self.count_records(decision_id)
    where(lsd_decisions_id: decision_id).count
  end

  # Retrieve all decision point-of-view records for a given decision ID
  def self.list_all(decision_id)
    where(lsd_decisions_id: decision_id)
  end

  # Update match and total for a specific alternative
  def self.updatePointofviewMatch(match, total, alternative_id)
    where(lsd_decisionalternatives_id: alternative_id).update_all(dpv_match: match, dpv_total: total)
  end
end
