class AddCategoryKeyToLsdChecklists < ActiveRecord::Migration[8.0]
  def change
    add_column :lsd_checklists, :category_key, :string
  end
end
