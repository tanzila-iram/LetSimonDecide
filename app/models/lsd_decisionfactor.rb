class LsdDecisionfactor < ApplicationRecord
  # Associations
  belongs_to :lsd_decision, class_name: 'LsdDecision', foreign_key: 'lsd_decisions_id'
  belongs_to :lsd_decisionfactorlist, class_name: "LsdFactorlist", foreign_key: :lsd_decisionfactorlist_id

  # Validations
  # validates :df_name, presence: true
  # validates :df_importance, presence: true, numericality: { only_integer: true, greater_than_or_equal_to: 0 }

  # Scopes
  scope :ordered_by_importance, -> { order(df_importance: :desc) }

  # Class Methods

  # Count records for a given decision
  def self.count_records(decisionid)
    where(lsd_decisions_id: decisionid).count
  end

  # Fetch factor IDs for a given decision
  def self.factorsId(decisionid)
    where(lsd_decisions_id: decisionid).pluck(:id)
  end

  # List all factors ordered by importance
  def self.list_all(decisionid)
    where(lsd_decisions_id: decisionid).ordered_by_importance
  end

  # Update importance for the selected factor
  def self.updateimportance(factor_id, importance)
    factor = find_by(id: factor_id)
    return false unless factor  # Handle case where record doesn't exist

    factor.update!(df_importance: importance)  # Use update! to raise error if update fails
  end

  # Reduce the importance value (-1) for all factors' decision
  def self.updateimportancevalues(decision_id, importance_deleted)
    where(lsd_decisions_id: decision_id)
      .where("df_importance > ?", importance_deleted)
      .update_all("df_importance = df_importance - 1")
  end

  # Retrieve the list of factor IDs and names from the DB
  def self.getActualDBFactors(decision_id)
    factors = where(lsd_decisions_id: decision_id).pluck(:id, :df_name)
    { "id" => factors.map(&:first), "name" => factors.map(&:second) }
  end

  # Instance Methods

  # Return the last factor id
  def returnLastFactorId
    id
  end
end
