class LsdSimontip < ApplicationRecord
  # Get all tips based on language
  def self.list_all(lang)
    where(lang: lang).pluck(:st_tip)
  end
end
