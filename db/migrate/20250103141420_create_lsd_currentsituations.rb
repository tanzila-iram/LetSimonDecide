class CreateLsdCurrentsituations < ActiveRecord::Migration[7.0]
  def up
    unless table_exists?(:lsd_currentsituations)
      create_table :lsd_currentsituations do |t|
        t.references :lsd_user, null: false, foreign_key: true # Foreign key reference to LsdUser
        t.text :cs_currentsituation, null: false # Text field for current situation
        t.integer :cs_importancelevel, null: false, default: 0 # Importance level with default value

        t.timestamps
      end
    end
  end

  def down
    if table_exists?(:lsd_currentsituations)
      drop_table :lsd_currentsituations
    end
  end
end
