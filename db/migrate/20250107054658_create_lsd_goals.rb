class CreateLsdGoals < ActiveRecord::Migration[7.0]
  def up
    unless table_exists?(:lsd_goals)
      create_table :lsd_goals do |t|
        t.references :lsd_user, null: false, foreign_key: true # Foreign key to LsdUser
        t.text :g_goals, null: false
        t.integer :g_importance, null: false, default: 0
        t.string :g_goalprogress, null: false, default: ""

        t.timestamps
      end
    end
  end

  def down
    if table_exists?(:lsd_goals)
      drop_table :lsd_goals
    end
  end
end
