class CreateLsdDecisionscorefactors < ActiveRecord::Migration[7.0]
  def up
    unless table_exists?(:lsd_decisionscorefactors)
      create_table :lsd_decisionscorefactors do |t|
        t.references :lsd_decisionalternative, null: false, foreign_key: true # Foreign key to LsdDecisionalternative
        t.references :lsd_decision, null: false, foreign_key: true # Foreign key to LsdDecision
        t.text :dsf_factorscores, null: false
        t.integer :dsf_total, null: false, default: 0

        t.timestamps
      end
    end
  end

  def down
    if table_exists?(:lsd_decisionscorefactors)
      drop_table :lsd_decisionscorefactors
    end
  end
end
