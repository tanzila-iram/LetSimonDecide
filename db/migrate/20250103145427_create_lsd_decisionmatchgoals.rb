class CreateLsdDecisionmatchgoals < ActiveRecord::Migration[7.0]
  def up
    unless table_exists?(:lsd_decisionmatchgoals)
      create_table :lsd_decisionmatchgoals do |t|
        t.references :lsd_goal, null: false, foreign_key: true # Foreign key to LsdGoal
        t.references :lsd_decision, null: false, foreign_key: true # Foreign key to LsdDecision
        t.text :dmg_alternativesmatch, default: "", null: false

        t.timestamps
      end
    end
  end

  def down
    if table_exists?(:lsd_decisionmatchgoals)
      drop_table :lsd_decisionmatchgoals
    end
  end
end
