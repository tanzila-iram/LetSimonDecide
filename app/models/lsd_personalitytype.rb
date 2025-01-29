class LsdPersonalitytype < ApplicationRecord
  belongs_to :lsd_user
  belongs_to :lsd_decision, class_name: 'LsdDecision', foreign_key: 'lsd_decisions_id'

  validates :pt_dominanttype, presence: true
  validates :pt_alternativetype, presence: true
  # Count records: returns 1 if user info exists, 0 otherwise
  def self.count_records(userid)
    where(lsd_users_id: userid).count
  end

  # Retrieve the user information for presenting a resume
  def self.getresume_record(userid)
    find_by(lsd_users_id: userid)
  end

  # Retrieve the decision style
  def self.get_personality_type(userid)
    # Using ActiveRecord query with parameterized inputs for security
    result = where(lsd_users_id: userid).pluck(:pt_dominanttype, :pt_alternativetype, :pt_tieparams)
    result.empty? ? "" : result
  end
end
