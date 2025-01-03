class CreateLsdDecisionmatchpersonalities < ActiveRecord::Migration[7.0]
  def up
    unless table_exists?(:lsd_decisionmatchpersonalities)
      create_table :lsd_decisionmatchpersonalities do |t|
        t.references :lsd_decision, null: false, foreign_key: true # Foreign key to LsdDecision
        t.integer :dmp_bestfit, null: false
        t.integer :dmp_goodfit, null: false
        t.text :dmp_poorfit, null: false

        t.timestamps
      end
    end
  end

  def down
    if table_exists?(:lsd_decisionmatchpersonalities)
      drop_table :lsd_decisionmatchpersonalities
    end
  end
end
