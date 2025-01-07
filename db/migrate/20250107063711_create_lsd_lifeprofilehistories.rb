class CreateLsdLifeprofilehistories < ActiveRecord::Migration[7.0]
  def up
    unless table_exists?(:lsd_lifeprofilehistories)
      create_table :lsd_lifeprofilehistories do |t|
        t.references :lsd_decision, null: false, foreign_key: true # Foreign key to LsdDecision
        t.text :goals, null: false
        t.text :currentsituations, null: false
        t.text :activities, null: false
        t.text :personalitytype
        t.integer :total_goals, default: 0, null: false
        t.integer :total_currentsituations, default: 0, null: false
        t.integer :total_activities, default: 0, null: false

        t.timestamps
      end
    end
  end

  def down
    if table_exists?(:lsd_lifeprofilehistories)
      drop_table :lsd_lifeprofilehistories
    end
  end
end
