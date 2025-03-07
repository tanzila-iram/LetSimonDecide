class LsdDecisionalternative < ApplicationRecord
  # Constants
  @@alter = ""

  # Associations
  belongs_to :lsd_decision, class_name: "LsdDecision", foreign_key: "lsd_decisions_id"
  belongs_to :lsd_alternative, class_name: "LsdAlternative", foreign_key: "lsd_alternatives_id", optional: true

  has_many :lsd_decisionscorefactors, class_name: "LsdDecisionscorefactor", foreign_key: "lsd_decisionalternatives_id", dependent: :destroy
  has_many :lsd_decisionpointofviews, class_name: "LsdDecisionpointofview", foreign_key: "lsd_decisionalternatives_id", dependent: :destroy
  has_many :lsd_decisionmatchactivities, class_name: "LsdDecisionmatchactivity", foreign_key: "lsd_decisionalternatives_id", dependent: :destroy
  has_many :lsd_decisionlifematches, class_name: "LsdDecisionlifematch", foreign_key: "lsd_decisionalternative_id", dependent: :destroy


  # Callbacks
  after_save :returnLastAlternativeId

  # Validations (Add specific validations as per your business logic)
  # validates :da_name, presence: true

  # Class Methods

  # Count records for a given decision
  def self.count_records(decisionid)
    where(lsd_decisions_id: decisionid).count
  end

  # List all alternatives for a given decision
  def self.list_all(decisionid)
    where(lsd_decisions_id: decisionid).to_a
  end

  # Insert the alternative into lifematch table
  def self.insert_alternative_life_match(alternative, decision)
    life_match = LsdDecisionlifematch.create(lsd_decisionalternative_id: alternative, lsd_decisions_id: decision)
    life_match.save!
  end

  # Destroy alternative from lifematch table
  def self.destroy_alternative_life_match(alternative)
    lifematch = LsdDecisionlifematch.find_by(lsd_decisionalternative_id: alternative)
    lifematch&.destroy
  end

  # Retrieve the list of alternatives without hitting the DB repeatedly
  def self.get_actual_db_alternatives(decisionid)
    alternatives = where(lsd_decisions_id: decisionid).select(:id, :da_name)
    {
      "id" => alternatives.map(&:id),
      "name" => alternatives.map(&:da_name)
    }
  end

  # Instance Methods

  # Return the last alternative id
  def returnLastAlternativeId
    id
  end

  # Class Methods for class-level variable @@alter
  def self.getAlter
    @@alter
  end

  def self.set_alter(alt1)
    @@alter = alt1
    true
  end

  # Get total alternatives used
  def self.get_total_alternatives_used
    distinct.count(:da_name)
  end
end
