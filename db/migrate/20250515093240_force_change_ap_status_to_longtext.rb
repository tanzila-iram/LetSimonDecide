class ForceChangeApStatusToLongtext < ActiveRecord::Migration[8.0]
  def up
    execute "ALTER TABLE lsd_decisionactionplans MODIFY ap_status LONGTEXT"
  end

  def down
    execute "ALTER TABLE lsd_decisionactionplans MODIFY ap_status VARCHAR(200)"
  end
end
