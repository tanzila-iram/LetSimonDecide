class LsdPersonalitytype < ApplicationRecord
  belongs_to :lsd_user

  validates :pt_dominanttype, presence: true
  validates :pt_alternativetype, presence: true
  # Count records: returns 1 if user info exists, 0 otherwise
  def self.countrecords(userid)
    where(lsd_user_id: userid).count
  end

  # Retrieve the user information for presenting a resume
  def self.getresumerecord(userid)
    find_by(lsd_user_id: userid)
  end

  # Retrieve the decision style
  def self.getpersonalitytype(userid)
    # Using ActiveRecord query with parameterized inputs for security
    result = where(lsd_user_id: userid).pluck(:pt_dominanttype, :pt_alternativetype, :pt_tieparams)
    result.empty? ? nil : result
  end
end
