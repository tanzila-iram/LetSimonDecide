class AddBlockedAtToLsdUsers < ActiveRecord::Migration[8.0]
  def change
    add_column :lsd_users, :blocked_at, :datetime
    add_index :lsd_users, :blocked_at
    add_index :lsd_users, [:state, :blocked_at]
  end
end
