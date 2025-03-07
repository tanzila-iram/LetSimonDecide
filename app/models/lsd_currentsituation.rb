class LsdCurrentsituation < ApplicationRecord
  # Association with LsdUser model (assuming LsdUser exists)
  belongs_to :lsd_user, foreign_key: "lsd_users_id"
  has_many :lsd_decisionmatchsituations, foreign_key: "lsd_currentsituation_id"
  # Validations
  validates :cs_currentsituation, :cs_importancelevel, presence: true

  # Count records: returns the count of currentsituations for a given user
  def self.count_records(userid)
    where(lsd_users_id: userid).count
  end

  # Retrieve the user information for presenting a resume
  def self.getresume_record(userid)
    where(lsd_users_id: userid)
      .select(:id, :cs_currentsituation)
      .first
  end

  # Retrieve all user information for presenting a resume
  def self.list_all(userid)
    where(lsd_users_id: userid)
      .order(cs_importancelevel: :asc)
  end
end
