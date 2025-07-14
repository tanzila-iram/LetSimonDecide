# app/models/lsd_checklist_translation.rb
class LsdChecklistTranslation < ApplicationRecord
    self.table_name = 'lsd_checklisttranslations'
  
    # tell Rails how to go back to the checklist:
    belongs_to :lsd_checklist,
               class_name:  'LsdChecklist',
               foreign_key: :id,
               inverse_of:  :translation
  end
  