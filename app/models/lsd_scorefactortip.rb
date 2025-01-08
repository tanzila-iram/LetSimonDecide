class LsdScorefactortip < ApplicationRecord
  belongs_to :lsd_checklist
  # Validations
  validates :lsd_checklist_id, presence: true

  # Associations (if any)

  # Retrieve all tips for a checklist according to language
  def self.getAllCheckListTips(checklist_id, locale)
    where(lsd_checklist_id: checklist_id)
      .select("id, sft_brieftip_#{locale} AS brief, sft_tip_#{locale} AS tip")
  end
end
