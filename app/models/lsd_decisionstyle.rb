class LsdDecisionstyle < ApplicationRecord
  belongs_to :lsd_user, foreign_key: "lsd_users_id"
  # Count records for a specific user
  def self.count_records(user_id)
    where(lsd_users_id: user_id).count
  end

  # Retrieve the user information for presenting a resume
  def self.getresume_record(user_id)
    find_by(lsd_users_id: user_id)
  end

  # Retrieve the decision style for a specific user
  def self.getdecisionstyle(user_id)
    where(lsd_users_id: user_id).pick(:ds_style) || ""
  end
end
