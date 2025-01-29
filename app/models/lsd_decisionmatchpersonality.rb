class LsdDecisionmatchpersonality < ApplicationRecord
  # Associations
  belongs_to :lsd_decision, class_name: "LsdDecision", foreign_key: :lsd_decisions_id

  # Validations
  validates :dmp_bestfit, :dmp_goodfit, presence: true
  validates :dmp_poorfit, presence: true

  # Methods

  # Check if a record exists for a given decision ID
  def self.existrecord(decision_id)
    where(lsd_decisions_id: decision_id).exists? ? 1 : 0
  end

  # Alternative method name to check if a record exists for a decision ID
  def self.existrecord_fordecision(decision_id)
    existrecord(decision_id)
  end

  # Retrieve all records for a given decision ID
  def self.list_all(decision_id)
    where(lsd_decisions_id: decision_id)
  end

  # Update the personality match for a given decision ID
  def self.updatePersonalityMatch(bestfit, goodfit, poorfit, decision_id)
    where(lsd_decisions_id: decision_id).update_all(
      dmp_bestfit: bestfit,
      dmp_goodfit: goodfit,
      dmp_poorfit: poorfit
    )
  end
end
