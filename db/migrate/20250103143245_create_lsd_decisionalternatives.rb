class CreateLsdDecisionalternatives < ActiveRecord::Migration[7.0]
  def up
    unless table_exists?(:lsd_decisionalternatives)
      create_table :lsd_decisionalternatives do |t|
        t.references :lsd_decision, null: false, foreign_key: true # Foreign key to LsdDecision
        t.string :da_name, null: false
        t.references :lsd_alternative, null: false, foreign_key: true # Foreign key to LsdAlternative

        t.timestamps
      end
    end
  end

  def down
    if table_exists?(:lsd_decisionalternatives)
      drop_table :lsd_decisionalternatives
    end
  end
end
