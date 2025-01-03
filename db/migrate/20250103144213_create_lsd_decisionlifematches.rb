class CreateLsdDecisionlifematches < ActiveRecord::Migration[7.0]
  def up
    unless table_exists?(:lsd_decisionlifematches)
      create_table :lsd_decisionlifematches do |t|
        t.references :lsd_decisionalternative, null: false, foreign_key: true # Foreign key to LsdDecisionalternative
        t.references :lsd_decision, null: false, foreign_key: true # Foreign key to LsdDecision
        t.integer :dlm_goals_total, null: false, default: 0
        t.integer :dlm_situation_total, null: false, default: 0
        t.integer :dlm_personality_total, null: false, default: 0
        t.integer :dlm_activities_total, null: false, default: 0

        t.timestamps
      end
    end
  end

  def down
    if table_exists?(:lsd_decisionlifematches)
      drop_table :lsd_decisionlifematches
    end
  end
end
