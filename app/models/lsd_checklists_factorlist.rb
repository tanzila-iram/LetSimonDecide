class LsdChecklistsFactorlist < ApplicationRecord
  # Associations
  belongs_to :lsd_factorlist
  belongs_to :lsd_checklist

  # Validations
  validates :lsd_checklists_id, presence: true
  validates :lsd_factorlist_id, presence: true
  validates :lsd_checklists_id, uniqueness: { scope: :lsd_factorlist_id, message: "This checklist-factorlist combination already exists" }

  # Class Methods

  # Retrieve all factorlists for a given checklist
  def self.get_factorlists_for_checklist(checklist_id)
    where(lsd_checklists_id: checklist_id).pluck(:lsd_factorlist_id)
  end
end
