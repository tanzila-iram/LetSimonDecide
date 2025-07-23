class LsdResource < ApplicationRecord
  # Associations
  belongs_to :lsd_checklist, class_name: "LsdChecklist", foreign_key: "lsd_checklists_id"

  # Validations
  validates :name, presence: true, length: { maximum: 255 }
  validates :resource, presence: true
  validates :sponsor, numericality: { only_integer: true, allow_nil: true }
  validates :name,
            uniqueness: {
              scope:      [:lsd_checklists_id, :resource, :name],
              message:    "and URL combination already exists for this checklist"
            }

  # Retrieve all checklist resources
  def self.list_all(checklist_id)
    where(lsd_checklists_id: checklist_id).select(:name, :resource, :sponsor)
  end

  # Retrieve all resources by checklist
  def self.list_allResourcesByChecklist(locale)
    find_by_sql(<<~SQL)
      (
        SELECT rc.resource,
               rc.id               AS sponsor,
               rc.lsd_checklists_id,
               rc.name,
               COALESCE(clt.`#{locale}`, cl.key) AS checklist
        FROM lsd_resourcecommissions rc
        JOIN lsd_checklists            cl
          ON rc.lsd_checklists_id = cl.id
        LEFT JOIN lsd_checklisttranslations clt
          ON cl.id = clt.id
      )
      UNION
      (
        SELECT r.resource,
               r.sponsor,
               r.lsd_checklists_id,
               r.name,
               COALESCE(clt.`#{locale}`, cl.key) AS checklist
        FROM lsd_resources r
        JOIN lsd_checklists            cl
          ON r.lsd_checklists_id = cl.id
        LEFT JOIN lsd_checklisttranslations clt
          ON cl.id = clt.id
      )
      ORDER BY lsd_checklists_id;
    SQL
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

  # only these columns will be searchable/filterable in ActiveAdmin
  def self.ransackable_attributes(auth_object = nil)
    %w[
      id
      lsd_checklists_id
      name
      resource
      sponsor
      created_at
      updated_at
    ]
  end

  # if you ever want to filter by the checklist association itself
  def self.ransackable_associations(auth_object = nil)
    %w[lsd_checklist]
  end

  # Retrieve all checklist resources
  def self.list_all(checklist_id)
    where(lsd_checklists_id: checklist_id).select(:name, :resource, :sponsor)
  end
end
