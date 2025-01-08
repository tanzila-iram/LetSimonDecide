class LsdTestimonial < ApplicationRecord
  validates :t_testimonial, :t_author, :lang, presence: true
  validates :t_flag, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  # Retrieve all testimonials based on locale
  def self.listAll(locale)
    where(lang: locale).order(t_flag: :desc).pluck(:t_testimonial, :t_author)
  end

  # Home page testimonial
  def self.hometestimonial(locale)
    testimonial = where(lang: locale, t_flag: 1).pluck(:t_testimonial, :t_author).first
    testimonial || ""
  end
end
