class ChangeActionPlanColumnsToLongtext < ActiveRecord::Migration[8.0]
  def change
    change_column :lsd_decisionactionplans, :ap_what, :longtext
    change_column :lsd_decisionactionplans, :ap_who, :longtext
    change_column :lsd_decisionactionplans, :ap_when, :longtext
    change_column :lsd_decisionactionplans, :ap_status, :longtext
  end
end
