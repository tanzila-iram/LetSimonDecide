class LsdResource < ApplicationRecord
  # Associations
  belongs_to :lsd_checklist, class_name: "LsdChecklist", foreign_key: "lsd_checklists_id"

  # Validations
  validates :name, presence: true, length: { maximum: 255 }
  validates :resource, presence: true
  validates :sponsor, numericality: { only_integer: true, allow_nil: true }

  # Retrieve all checklist resources
  def self.list_all(checklist_id)
    where(lsd_checklists_id: checklist_id).select(:name, :resource, :sponsor)
  end

  # Retrieve all resources by checklist
  def self.list_allResourcesByChecklist(locale)
    res = find_by_sql([
      "(
        SELECT lsd_resourcecommissions.resource,
               lsd_resourcecommissions.id AS sponsor,
               lsd_resourcecommissions.lsd_checklists_id,
               lsd_resourcecommissions.name,
               lsd_checklisttranslations.`#{locale}` AS checklist
        FROM lsd_resourcecommissions
        INNER JOIN lsd_checklisttranslations
        ON lsd_resourcecommissions.lsd_checklists_id = lsd_checklisttranslations.id
      ) UNION (
        SELECT R.resource,
               R.sponsor,
               R.lsd_checklists_id,
               R.name,
               CLT.`#{locale}` AS checklist
        FROM lsd_resources R
        INNER JOIN lsd_checklisttranslations CLT
        ON R.lsd_checklists_id = CLT.id
      )
      ORDER BY lsd_checklists_id"
    ])
    res.present? ? res : nil
  end

  # Retrieve all fun resources
  def self.list_allFunResources
    res = find_by_sql([
      "SELECT resource, sponsor, name FROM lsd_resourcesfunies"
    ])
    res.presence || nil
  end

  # Retrieve all commission resources by checklist
  def self.list_allCommissionResources(check)
    res = find_by_sql([
      "SELECT id, resource, name
       FROM lsd_resourcecommissions
       WHERE lsd_resourcecommissions.lsd_checklists_id = ?
       ORDER BY lsd_resourcecommissions.name ASC", check
    ])
    res.presence || nil
  end
end
