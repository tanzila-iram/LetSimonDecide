class AddLsdDecisionCategoryToLsdChecklists < ActiveRecord::Migration[8.0]
  def change
    unless column_exists?(:lsd_checklists, :decision_category_id)
      add_reference :lsd_checklists,
                    :decision_category,
                    null: false,
                    foreign_key: true,
                    index: true
    end
  end
end
