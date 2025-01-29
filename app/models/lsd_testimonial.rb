class LsdTestimonial < ApplicationRecord
  validates :t_testimonial, :t_author, :lang, presence: true
  validates :t_flag, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  # Retrieve all testimonials based on locale
  def self.list_all(locale)
    where(lang: locale).order(t_flag: :desc).pluck(:t_testimonial, :t_author)
  end

  # Home page testimonial
  def self.hometestimonial(locale)
    res = find_by_sql(["SELECT T.t_testimonial, T.t_author FROM lsd_testimonials T WHERE T.t_flag = 1 and T.lang='"+"#{locale}"+"'"])
    res ? res[0] : ""
  end
end
