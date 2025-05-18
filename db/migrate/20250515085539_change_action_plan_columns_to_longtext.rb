class ChangeActionPlanColumnsToLongtext < ActiveRecord::Migration[8.0]
  def up
    change_column :lsd_decisionactionplans, :ap_what, :longtext, default: nil
    change_column :lsd_decisionactionplans, :ap_who, :longtext, default: nil
    change_column :lsd_decisionactionplans, :ap_when, :longtext, default: nil
    change_column :lsd_decisionactionplans, :ap_status, :longtext, default: nil
  end

  def down
    change_column :lsd_decisionactionplans, :ap_what, :text
    change_column :lsd_decisionactionplans, :ap_who, :text
    change_column :lsd_decisionactionplans, :ap_when, :text
    change_column :lsd_decisionactionplans, :ap_status, :text
  end
end
