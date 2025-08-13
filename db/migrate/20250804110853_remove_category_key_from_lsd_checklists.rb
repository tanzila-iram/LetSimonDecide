class RemoveCategoryKeyFromLsdChecklists < ActiveRecord::Migration[8.0]
  def change
    remove_column :lsd_checklists, :category_key, :string
  end
end
