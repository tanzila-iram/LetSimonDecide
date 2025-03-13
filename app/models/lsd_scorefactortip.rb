class LsdScorefactortip < ApplicationRecord
  belongs_to :lsd_checklist
  # Validations
  validates :lsd_checklist_id, presence: true

  # Associations (if any)

  # Retrieve all tips for a checklist according to language
  def self.getAllCheckListTips(checklist_id, locale)
    column_brief = "`sft_brieftip_#{locale}`"
    column_tip = "`sft_tip_#{locale}`"
    where(lsd_checklist_id: checklist_id)
      .select("id, #{column_brief} AS brief, #{column_tip} AS tip")
  end
end
