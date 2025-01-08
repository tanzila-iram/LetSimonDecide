class LsdCurrentsituation < ApplicationRecord
  # Association with LsdUser model (assuming LsdUser exists)
  belongs_to :lsd_user
  has_many :lsd_decisionmatchsituations, dependent: :destroy

  # Validations
  validates :cs_currentsituation, :cs_importancelevel, presence: true

  # Count records: returns the count of currentsituations for a given user
  def self.countrecords(userid)
    where(lsd_user_id: userid).count
  end

  # Retrieve the user information for presenting a resume
  def self.getresumerecord(userid)
    where(lsd_user_id: userid)
      .select(:id, :cs_currentsituation)
      .first
  end

  # Retrieve all user information for presenting a resume
  def self.listAll(userid)
    where(lsd_user_id: userid)
      .order(cs_importancelevel: :asc)
  end
end
