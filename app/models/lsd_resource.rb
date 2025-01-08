class LsdResource < ApplicationRecord
  # Associations
  belongs_to :lsd_checklist, class_name: "LsdChecklist", foreign_key: "lsd_checklists_id"

  # Validations
  validates :name, presence: true, length: { maximum: 255 }
  validates :resource, presence: true
  validates :sponsor, numericality: { only_integer: true, allow_nil: true }

  # Retrieve all checklist resources
  def self.listAll(checklist_id)
    where(lsd_checklists_id: checklist_id).select(:name, :resource, :sponsor)
  end

  # Retrieve all resources by checklist
  def self.listAllResourcesByChecklist(locale)
    # Combine the two queries using UNION in ActiveRecord
    resource_commissions = LsdResourcecommission
      .joins("INNER JOIN lsd_checklisttranslations CLT ON lsd_resourcecommissions.lsd_checklists_id = CLT.id")
      .select("lsd_resourcecommissions.resource, lsd_resourcecommissions.id AS sponsor, lsd_resourcecommissions.lsd_checklists_id, lsd_resourcecommissions.name, lsd_checklisttranslations.#{locale} AS checklist")

    resources = LsdResource
      .joins("INNER JOIN lsd_checklisttranslations CLT ON lsd_resources.lsd_checklists_id = CLT.id")
      .select("lsd_resources.resource, lsd_resources.sponsor, lsd_resources.lsd_checklists_id, lsd_resources.name, lsd_checklisttranslations.#{locale} AS checklist")

    # Union the two queries
    (resource_commissions + resources).sort_by(&:lsd_checklists_id)
  end

  # Retrieve all fun resources
  def self.listAllFunResources
    LsdResourcefuny.select(:resource, :sponsor, :name)
  end

  # Retrieve all commission resources by checklist
  def self.listAllCommissionResources(check)
    LsdResourcecommission.where(lsd_checklists_id: check).order(name: :asc).select(:id, :resource, :name)
  end
end
