class LsdDecisionlifematch < ApplicationRecord
  # Associations
  belongs_to :lsd_decisionalternative, class_name: 'LsdDecisionalternative', foreign_key: 'lsd_decisionalternative_id'
  belongs_to :lsd_decision, class_name: 'LsdDecision', foreign_key: 'lsd_decisions_id'

  # Validations
  validates :lsd_decisions_id, presence: true
  validates :dlm_goals_total, :dlm_situation_total, :dlm_personality_total, :dlm_activities_total, numericality: { only_integer: true, greater_than_or_equal_to: 0 }

  # Class Methods

  def self.updateAlternativeGoalTotal(alternative, value)
    where(lsd_decisionalternative_id: alternative).update_all("dlm_goals_total = dlm_goals_total + #{value}")
  end

  def self.updateAlternativeGoalTotal_set(alternative, value)
    where(lsd_decisionalternative_id: alternative).update_all("dlm_goals_total = dlm_goals_total - #{value}")
  end

  def self.updateAlternativeSituationTotal(alternative, value)
    where(lsd_decisionalternative_id: alternative).update_all("dlm_situation_total = dlm_situation_total + #{value}")
  end

  def self.updateAlternativeSituationTotal_set(alternative, value)
    where(lsd_decisionalternative_id: alternative).update_all("dlm_situation_total = dlm_situation_total - #{value}")
  end

  def self.updateAlternativePersonalityTotal(alternative_best, alternative_good, best_total = 3, good_total = 2)
    where(lsd_decisionalternative_id: alternative_best).update_all(dlm_personality_total: best_total)
    where(lsd_decisionalternative_id: alternative_good).update_all(dlm_personality_total: good_total)
  end

  def self.updateAlternativePersonalityTotal_set(alternative_best, alternative_good, decision_id, best_total = 3, good_total = 2)
    where(lsd_decisions_id: decision_id).update_all(dlm_personality_total: 0)
    where(lsd_decisionalternative_id: alternative_best).update_all(dlm_personality_total: best_total)
    where(lsd_decisionalternative_id: alternative_good).update_all(dlm_personality_total: good_total)
  end

  def self.updateAlternativeActivityTotal(alternative, total)
    where(lsd_decisionalternative_id: alternative).update_all(dlm_activities_total: total)
  end

  def self.list_all(decision_id)
    where(lsd_decisions_id: decision_id)
  end
end
