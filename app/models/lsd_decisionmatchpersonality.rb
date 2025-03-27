class LsdDecisionmatchpersonality < ApplicationRecord
  # Associations
  belongs_to :lsd_decision, class_name: "LsdDecision", foreign_key: :lsd_decisions_id

  # Validations
  validates :dmp_bestfit, :dmp_goodfit, presence: true
  validates :dmp_poorfit, presence: true

  # Methods
  # Returns 1 if a personality match record exists for a decision, 0 otherwise
  def self.existrecord(decision_id)
    LsdDecisionmatchpersonality.exists?(lsd_decisions_id: decision_id) ? 1 : 0
  end

  # Returns 1 if a personality match record exists for a decision, 0 otherwise
  def self.existrecord_fordecision(decision_id)
    exists?(lsd_decisions_id: decision_id) ? 1 : 0
  end

  # Returns the first match record for the given decision ID, or nil
  def self.list_all(decision_id)
    LsdDecisionmatchpersonality.find_by(lsd_decisions_id: decision_id)
  end

  # Updates match fit levels for a specific decision ID
  def self.updatePersonalityMatch(bestfit, goodfit, poorfit, decision_id)
    LsdDecisionmatchpersonality.where(lsd_decisions_id: decision_id).update_all(
      dmp_bestfit: bestfit,
      dmp_goodfit: goodfit,
      dmp_poorfit: poorfit
    )
  end

end
