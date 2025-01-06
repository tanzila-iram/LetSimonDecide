class CreateLsdDecisionmatchactivities < ActiveRecord::Migration[7.0]
  def up
    unless table_exists?(:lsd_decisionmatchactivities)
      create_table :lsd_decisionmatchactivities do |t|
        t.references :lsd_decisionalternative, null: false, foreign_key: true # Foreign key to LsdDecisionalternative
        t.references :lsd_decision, null: false, foreign_key: true # Foreign key to LsdDecision
        t.text :dma_activities, default: "", null: false

        t.timestamps
      end
    end
  end

  def down
    if table_exists?(:lsd_decisionmatchactivities)
      drop_table :lsd_decisionmatchactivities
    end
  end
end
