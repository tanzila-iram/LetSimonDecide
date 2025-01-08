class LsdSimonmessage < ApplicationRecord
  validates :show, presence: true, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :en_us, :es_mx, presence: true
  # Get home message based on language
  def self.getHomeMessage(lang)
    result = where(id: 1).select("show", "#{lang} AS msg").first
    result
  end
end
