class LsdPress < ApplicationRecord
  # Validations
  validates :p_title, presence: true
  validates :p_description, presence: true

  # Scopes
  scope :ordered_by_date, -> { order(p_date: :desc) }
  scope :flagged, -> { where(p_flag: 1) }

  # Retrieve all press ordered by date descending
  def self.list_all
    ordered_by_date
  end

  # Home press (flagged press with logo and stars)
  def self.homepress
    flagged.select(:p_logo, :p_stars).first || {}
  end
end
