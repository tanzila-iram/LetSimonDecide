class LsdAlternative < ApplicationRecord
  # Associations
  belongs_to :lsd_checklist
  has_many :lsd_decisionalternatives, class_name: 'LsdDecisionalternative', foreign_key: 'lsd_alternatives_id', dependent: :destroy

  # Validations
  validates :en_us, presence: true
  validates :status, presence: true, numericality: { only_integer: true }

  # Scopes
  scope :active, -> { where(status: 1) }  # Retrieve active alternatives
  scope :inactive, -> { where(status: 0) } # Retrieve inactive alternatives
end
