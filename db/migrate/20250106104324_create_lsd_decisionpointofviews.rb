class CreateLsdDecisionpointofviews < ActiveRecord::Migration[7.0]
  def up
    unless table_exists?(:lsd_decisionpointofviews)
      create_table :lsd_decisionpointofviews do |t|
        t.references :lsd_decisionalternative, null: false, foreign_key: true # Foreign key to LsdDecisionalternative
        t.references :lsd_decision, null: false, foreign_key: true # Foreign key to LsdDecision
        t.text :dpv_match, null: false, default: ""
        t.integer :dpv_total, null: false, default: 0

        t.timestamps
      end
    end
  end

  def down
    if table_exists?(:lsd_decisionpointofviews)
      drop_table :lsd_decisionpointofviews
    end
  end
end
