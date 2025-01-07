class CreateLsdSimontips < ActiveRecord::Migration[7.0]
  def up
    unless table_exists?(:lsd_simontips)
      create_table :lsd_simontips do |t|
        t.text :st_tip, null: false
        t.string :lang, null: false, default: "en-US"

        t.timestamps
      end
    end
  end

  def down
    if table_exists?(:lsd_simontips)
      drop_table :lsd_simontips
    end
  end
end
