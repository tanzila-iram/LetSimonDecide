class AddDeletedAtToLsdDecisions < ActiveRecord::Migration[8.0]
  def change
    add_column :lsd_decisions, :deleted_at, :datetime
  end
end
