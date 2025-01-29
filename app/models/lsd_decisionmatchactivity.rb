class LsdDecisionmatchactivity < ApplicationRecord
  # Associations

  belongs_to :lsd_decisionalternative
  belongs_to :lsd_decision

  validates :dma_activities, presence: true
  # Class Methods

  # Check if an activity match record exists for a specific alternative and decision
  def self.existrecord(decision_id, alternative_id)
    exists?(lsd_decisions_id: decision_id, lsd_decisionalternatives_id: alternative_id) ? 1 : 0
  end

  # Check if an activity match record exists for a specific decision
  def self.existrecord_fordecision(decision_id)
    exists?(lsd_decisions_id: decision_id) ? 1 : 0
  end

  # Count the number of activity matches for a given decision ID
  def self.count_records(decision_id)
    where(lsd_decisions_id: decision_id).count
  end

  # Retrieve all activity matches for a given decision ID
  def self.list_all(decision_id)
    where(lsd_decisions_id: decision_id)
  end

  # Update the activities match for a specific alternative
  def self.updateActivitiesMatch(match, alternative_id)
    where(lsd_decisionalternatives_id: alternative_id).update_all(dma_activities: match)
  end
end
