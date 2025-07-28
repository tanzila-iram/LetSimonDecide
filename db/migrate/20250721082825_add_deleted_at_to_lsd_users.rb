class AddDeletedAtToLsdUsers < ActiveRecord::Migration[8.0]
  def change
    add_column :lsd_users, :deleted_at, :datetime
    add_index :lsd_users, :deleted_at
  end
end
