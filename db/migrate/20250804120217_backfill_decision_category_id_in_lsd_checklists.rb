class BackfillDecisionCategoryIdInLsdChecklists < ActiveRecord::Migration[8.0]
  def up
    LsdChecklist.reset_column_information
    LsdDecisionCategory.reset_column_information

    LsdChecklist.where(decision_category_id: nil).find_each do |checklist|
      next unless checklist.category_key.present?
      # Try to match the category_key with en_US, es_MX, or key
      cat = LsdDecisionCategory.find_by('en_US = ? OR es_MX = ? OR key = ?', checklist.category_key, checklist.category_key, checklist.category_key)
      checklist.update_column(:decision_category_id, cat.id) if cat
    end
  end

  def down
    # Optional: Clear the IDs if rolling back
    # LsdChecklist.update_all(decision_category_id: nil)
  end
end
