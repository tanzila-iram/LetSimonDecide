class LsdCountry < ApplicationRecord
  # Validations
  validates :key, presence: true, uniqueness: true

  # Associations
  # Add associations here if the `LsdCountry` model is related to other models.
  # For example:
  # has_many :lsd_regions
end
