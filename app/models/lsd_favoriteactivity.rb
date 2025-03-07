class LsdFavoriteactivity < ApplicationRecord
  # Associations
  belongs_to :lsd_user, foreign_key: "lsd_users_id"

  # Validations
  validates :fa_name, presence: true

  # Methods

  # Count the number of records for a specific user
  def self.count_records(userid)
    where(lsd_users_id: userid).count
  end

  # Retrieve the user's favorite activities for a resume, ordered by importance
  def self.getresume_record(userid)
    where(lsd_users_id: userid).order(fa_importance: :desc).pluck(:fa_name)
  end

  # Retrieve all favorite activities for a user, ordered by importance
  def self.list_all(userid)
    where(lsd_users_id: userid).order(fa_importance: :desc)
  end

  # Update importance for a specific activity
  def self.updateimportance(activity_id, importance)
    where(id: activity_id).update_all(fa_importance: importance)
  end
end
