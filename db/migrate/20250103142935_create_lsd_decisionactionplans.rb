class CreateLsdDecisionactionplans < ActiveRecord::Migration[7.0]
  def up
    unless table_exists?(:lsd_decisionactionplans)
      create_table :lsd_decisionactionplans do |t|
        t.references :lsd_decision, null: false, foreign_key: true # Foreign key to LsdDecision
        t.string :ap_what, null: false
        t.string :ap_who, null: false
        t.string :ap_when, null: false
        t.string :ap_status, null: false

        t.timestamps
      end
    end
  end

  def down
    if table_exists?(:lsd_decisionactionplans)
      drop_table :lsd_decisionactionplans
    end
  end
end
