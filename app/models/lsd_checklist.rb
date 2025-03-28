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
  def self.list_all(locale)
    res = find_by_sql([ "SELECT CL.id, CL.category_key, CL.grydz_script, CLT.`#{locale}` as locale, CLT.`desc_#{locale}` as description FROM lsd_checklists CL, lsd_checklisttranslations CLT WHERE CL.id = CLT.id and CL.state = '1' and CLT.`#{locale}` != '' ORDER BY CL.category_key, CLT.`#{locale}` " ])
    res ? res : nil
  end # end

  # Check if a checklist has alternatives
  def self.has_alternative(checklist_id)
    find_by(id: checklist_id)&.alternatives
  end

  # Check if a checklist has resources
  def self.has_resources(checklist_id)
    res = find_by_sql(["SELECT resources FROM lsd_checklists WHERE id = #{checklist_id} LIMIT 1"])
    res ? res : nil
  end #end

  # Retrieve factor categories for a checklist
  def self.factorcategories(checklist_id)
    find_by(id: checklist_id)&.factorcategories
  end

  # Retrieve wiki content
  def self.wiki(checklist_id, locale)
    column_name = "`CLT`.`wiki_#{locale}`"  # Escape column name properly

    joins("INNER JOIN lsd_checklisttranslations CLT ON CLT.id = lsd_checklists.id")
      .where("lsd_checklists.id = ?", checklist_id)
      .pluck(Arel.sql(column_name))  # Use Arel.sql to explicitly allow safe SQL execution
      .first
  end

  # Retrieve Google content
  def self.google(checklist_id, locale)
    column_name = "`CLT`.`google_#{locale}`"  # Ensure column name is properly escaped

    joins("INNER JOIN lsd_checklisttranslations CLT ON CLT.id = lsd_checklists.id")
      .where("lsd_checklists.id = ?", checklist_id)
      .pluck(Arel.sql(column_name))  # Use Arel.sql to explicitly allow safe SQL execution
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
