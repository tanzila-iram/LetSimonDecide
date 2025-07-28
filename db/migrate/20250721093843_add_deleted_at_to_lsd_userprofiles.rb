class AddDeletedAtToLsdUserprofiles < ActiveRecord::Migration[8.0]
  def change
    add_column :lsd_userprofiles, :deleted_at, :datetime
    add_index :lsd_userprofiles, :deleted_at
  end
end
