class LsdDecisionscorefactor < ApplicationRecord
  # Associations (if applicable)
  belongs_to :lsd_decision, class_name: "LsdDecision", foreign_key: "lsd_decisions_id"
  belongs_to :lsd_decisionalternative, class_name: "LsdDecisionalternative", foreign_key: "lsd_decisionalternatives_id"

  # Validations (add any required validations)
  validates :dsf_total, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :dsf_factorscores, presence: true

  # Scopes
  scope :for_decision, ->(decision_id) { where(lsd_decisions_id: decision_id) }
  scope :for_alternative, ->(alternative_id) { where(lsd_decisionalternatives_id: alternative_id) }

  # Class Methods

  # Count records for a specific decision
  def self.count_records(decision_id)
    for_decision(decision_id).count
  end

  # Check if a record exists for a specific decision (returns true or false)
  def self.existrecord?(decision_id)
    for_decision(decision_id).exists?
  end

  # List all records for a specific decision
  def self.list_all(decision_id)
    for_decision(decision_id)
  end

  # Get factor scores for a specific alternative and decision
  def self.getMatch(alternative_id, decision_id)
    for_decision(decision_id).for_alternative(alternative_id).pick(:dsf_factorscores) || 0
  end

  # Update factor scores for a specific alternative
  def self.updateFactorsScores(total, match, alternative)
    where(lsd_decisionalternatives_id: alternative)
      .update_all(dsf_factorscores: match, dsf_total: total)
  end

  # Reset factor scores for a specific decision
  def self.resetFactorsScores(decision_id)
    for_decision(decision_id).update_all(dsf_factorscores: "", dsf_total: 0)
  end

  # Validate a given URL format (useful for any future URL validations)
  def self.validateURI(url)
    url_regex = %r{\A(^$|https?:\/\/[a-z0-9]+([\-\.][a-z0-9]+)*\.[a-z]{2,5}(:[0-9]{1,5})?(\/.*)?$)\z}i
    url =~ url_regex
  end
end
