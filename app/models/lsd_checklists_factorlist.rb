class LsdChecklistsFactorlist < ApplicationRecord
  # Associations
   belongs_to :lsd_checklist,   foreign_key: 'lsd_checklists_id'
  belongs_to :lsd_factorlist,  foreign_key: 'lsd_factorlist_id'

  # Validations
  validates :lsd_checklists_id, presence: true
  validates :lsd_factorlist_id, presence: true
  validates :lsd_checklists_id, uniqueness: { scope: :lsd_factorlist_id, message: "This checklist-factorlist combination already exists" }

  # Class Methods

  # Retrieve all factorlists for a given checklist
  def self.get_factorlists_for_checklist(checklist_id)
    where(lsd_checklists_id: checklist_id).pluck(:lsd_factorlist_id)
  end

  # Allow these columns in Ransack filters/searches
  def self.ransackable_attributes(auth_object = nil)
    %w[
      id
      lsd_checklists_id
      lsd_factorlist_id
      created_at
      updated_at
    ]
  end

  # Allow filtering by these associations
  def self.ransackable_associations(auth_object = nil)
    %w[lsd_checklist lsd_factorlist]
  end
  
end
