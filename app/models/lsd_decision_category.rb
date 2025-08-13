class LsdDecisionCategory < ApplicationRecord
  has_many :lsd_checklists, inverse_of: :decision_category, dependent: :nullify

  validates :en_US, presence: true
  validates :es_MX, presence: true

  # Tell Ransack which columns are searchable
  def self.ransackable_attributes(auth_object = nil)
    %w[id key en_US es_MX created_at updated_at]
  end

  def localized_name(locale = I18n.locale)
    case locale.to_s
    when "es", "es-MX", "es_MX"
      self.es_MX.presence || self.en_US
    else
      self.en_US
    end
  end

  # (Optional) if you ever want to search associations
  # def self.ransackable_associations(auth_object = nil)
  #   %w[lsd_checklists]
  # end
end
