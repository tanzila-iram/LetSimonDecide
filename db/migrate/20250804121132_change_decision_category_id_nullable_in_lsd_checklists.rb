class ChangeDecisionCategoryIdNullableInLsdChecklists < ActiveRecord::Migration[8.0]
  def change
    change_column_null :lsd_checklists, :decision_category_id, true
  end
end
