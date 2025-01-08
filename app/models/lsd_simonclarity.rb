class LsdSimonclarity < ApplicationRecord
  validates :sc_week, presence: true, numericality: { only_integer: true, greater_than: 0 }
  validates :sc_article_name, :sc_article_txt, :lang, presence: true
  validates :default_clarity, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  # Retrieve article based on week and language
  def self.getArticle(week, lang)
    result = where("sc_week = ? OR default_clarity = 1", week)
      .where("lang LIKE ?", lang)
      .order(default_clarity: :desc)
      .limit(2)
    result.size == 2 ? result.second : result.first
  end
end
