class LsdChecklist < ApplicationRecord
  belongs_to :alternative, class_name: "LsdAlternative", foreign_key: :alternatives, optional: true
  belongs_to :factor, class_name: "LsdFactorlist", foreign_key: :factors, optional: true
  belongs_to :resource, class_name: "LsdResource", foreign_key: :resources, optional: true

  has_many :lsd_resources, dependent: :destroy
  has_many :lsd_scorefactortips, dependent: :destroy

  # Validations
  validates :key, presence: true, uniqueness: true
  validates :category_key, presence: true
  validates :state, presence: true, numericality: { only_integer: true }

  # Scopes
  scope :active, -> { where(state: 1) }
  scope :with_locale, ->(locale) { select("id, category_key, grydz_script, CLT.#{locale} AS locale, CLT.desc_#{locale} AS description") }

  # Class Methods

  # Retrieve all checklists
  def self.listAll(locale)
    joins("INNER JOIN lsd_checklisttranslations CLT ON lsd_checklists.id = CLT.id")
      .active
      .where.not("CLT.#{locale}" => "")
      .select("lsd_checklists.id, lsd_checklists.category_key, lsd_checklists.grydz_script, CLT.#{locale} AS locale, CLT.desc_#{locale} AS description")
      .order("lsd_checklists.category_key, CLT.#{locale}")
  end

  # Check if a checklist has alternatives
  def self.has_alternative(checklist_id)
    find_by(id: checklist_id)&.alternatives
  end

  # Check if a checklist has resources
  def self.has_resources(checklist_id)
    find_by(id: checklist_id)&.resources
  end

  # Retrieve factor categories for a checklist
  def self.factorcategories(checklist_id)
    find_by(id: checklist_id)&.factorcategories
  end

  # Retrieve wiki content
  def self.wiki(checklist_id, locale)
    joins("INNER JOIN lsd_checklisttranslations CLT ON CLT.id = lsd_checklists.id")
      .where(id: checklist_id)
      .pluck("CLT.wiki_#{locale}")
      .first
  end

  # Retrieve Google content
  def self.google(checklist_id, locale)
    joins("INNER JOIN lsd_checklisttranslations CLT ON CLT.id = lsd_checklists.id")
      .where(id: checklist_id)
      .pluck("CLT.google_#{locale}")
      .first
  end

  # Retrieve new checklists for the homepage
  def self.newChecklists(locale)
    joins("INNER JOIN lsd_checklisttranslations CLT ON lsd_checklists.id = CLT.id")
      .where(flag: 1)
      .select("lsd_checklists.id, CLT.#{locale} AS name")
      .order("CLT.#{locale}")
  end
end
