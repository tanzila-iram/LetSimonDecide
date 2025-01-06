class CreateLsdDecisionmatchsituations < ActiveRecord::Migration[7.0]
  def up
    unless table_exists?(:lsd_decisionmatchsituations)
      create_table :lsd_decisionmatchsituations do |t|
        t.references :lsd_currentsituation, null: false, foreign_key: true # Foreign key to LsdCurrentsituation
        t.references :lsd_decision, null: false, foreign_key: true # Foreign key to LsdDecision
        t.text :dms_alternativesmatch, null: false

        t.timestamps
      end
    end
  end

  def down
    if table_exists?(:lsd_decisionmatchsituations)
      drop_table :lsd_decisionmatchsituations
    end
  end
end
