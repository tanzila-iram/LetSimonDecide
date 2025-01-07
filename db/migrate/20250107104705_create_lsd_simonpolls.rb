class CreateLsdSimonpolls < ActiveRecord::Migration[7.0]
  def up
    unless table_exists?(:lsd_simonpolls)
      create_table :lsd_simonpolls do |t|
        t.string :sp_name, null: false
        t.string :sp_language, null: false, default: "en-US"
        t.string :sp_pollcode, null: false
        t.integer :sp_home_flag, null: false, default: 0

        t.timestamps
      end
    end
  end

  def down
    if table_exists?(:lsd_simonpolls)
      drop_table :lsd_simonpolls
    end
  end
end
