# app/models/lsd_checklist_translation.rb
class LsdChecklistTranslation < ApplicationRecord
    self.table_name = 'lsd_checklisttranslations'
  
  belongs_to :lsd_checklist, 
    primary_key: :key,  # Use key column from LsdChecklist
    foreign_key: :key,  # Match with key column in this table
    inverse_of: :translation

  validates :key, presence: true, uniqueness: true

  before_validation :lsd_checklist_translation_columns

  private


  def lsd_checklist_translation_columns
    %w(desc_en-US desc_es-MX wiki_en-US wiki_es-MX google_en-US google_es-MX).each do |col|
      self[col] = "" if self[col].nil?
    end
  end

end