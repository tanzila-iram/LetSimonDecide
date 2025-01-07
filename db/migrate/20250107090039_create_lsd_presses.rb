class CreateLsdPresses < ActiveRecord::Migration[7.0]
  def up
    unless table_exists?(:lsd_presses)
      create_table :lsd_presses do |t|
        t.string :p_title, null: false
        t.text :p_description, null: false
        t.string :p_logo
        t.string :p_link, null: false
        t.integer :p_stars, default: 0, null: false
        t.date :p_date
        t.integer :p_flag, default: 0, null: false

        t.timestamps
      end
    end
  end

  def down
    if table_exists?(:lsd_presses)
      drop_table :lsd_presses
    end
  end
end
