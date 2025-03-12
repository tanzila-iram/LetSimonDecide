class LsdScorefactortip < ApplicationRecord
  belongs_to :lsd_checklist
  # Validations
  validates :lsd_checklist_id, presence: true

  # Associations (if any)

  # Retrieve all tips for a checklist according to language
  def self.getAllCheckListTips(checklist_id, locale)
    # Ensure the correct column name format
    locale = locale.tr('_', '-') # Convert en_US back to en-US
  
    sanitized_locale_brief = ActiveRecord::Base.connection.quote_column_name("sft_brieftip_#{locale}")
    sanitized_locale_tip = ActiveRecord::Base.connection.quote_column_name("sft_tip_#{locale}")
  
    where(lsd_checklist_id: checklist_id)
      .select("id, #{sanitized_locale_brief} AS brief, #{sanitized_locale_tip} AS tip")
  end
end
