class LsdSimonpoll < ApplicationRecord
  validates :sp_name, :sp_language, :sp_pollcode, presence: true
  validates :sp_pollcode, uniqueness: true
  validates :sp_home_flag, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  # Retrieve poll code for homepage
  def self.list_all(locale)
    order_direction = locale == "en-US" ? :asc : :desc
    select(:sp_pollcode)
      .where(sp_language: locale)
      .order(id: order_direction)
      .pluck(:sp_pollcode)
  end
end
