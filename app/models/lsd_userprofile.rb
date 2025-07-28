class LsdUserprofile < ApplicationRecord
  attr_accessor :change_password, :password_confirmation

  acts_as_paranoid
  
  belongs_to :lsd_user, foreign_key: :id

  # enum up_language: { "en-US": "en-US", "es-MX": "es-MX" }, _suffix: true

  # # Validations
  # validates :up_publicname, length: { maximum: 20 }
  # validates :up_firstname, :up_lastname, length: { maximum: 50 }
  # validates :up_language, presence: true # , inclusion: { in: up_languages.keys }
  # validates :up_countrycode, presence: true
  # validates :up_birthday, presence: true
  # validates :up_panelparticipate, inclusion: { in: [0, 1, 2], message: "must be 0, 1, or 2" }

  # validate :postal_or_city_presence

  # Count records - returns true if the user information exists, false otherwise
  def self.existrecord(userid)
    exists?(id: userid)
  end

  # Retrieve user information for presenting a resume
  def self.getresume_record(userid)
    find_by(id: userid)
  end

  # Retrieve the user public name
  def self.getuserpublicname(userid)
    user_profile = find_by(id: userid)
    user_profile&.up_publicname || ""
  end

  # Generate an array of years for birthdays (from 90 years ago to 14 years ago)
  def self.birthday_year(year_array)
    (Time.now.year - 90..Time.now.year - 14).each_with_index do |year, index|
      year_array[index] = year
    end
  end

  # Retrieve the client promo code
  def self.find_promocode(code)
    promocode = find_by(promocode: code)
    promocode&.promocode || "foo"
  end

  private

  def postal_or_city_presence
    if up_postalcode.blank? && up_city.blank?
      errors.add(:base, "Either postal code or city must be provided")
    end
  end
end
