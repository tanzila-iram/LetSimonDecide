class CreateLsdSimonmessages < ActiveRecord::Migration[7.0]
  def up
    unless table_exists?(:lsd_simonmessages)
      create_table :lsd_simonmessages do |t|
        t.integer :show, null: false, default: 0
        t.text :en_us
        t.text :es_mx

        t.timestamps
      end
    end
  end

  def down
    if table_exists?(:lsd_simonmessages)
      drop_table :lsd_simonmessages
    end
  end
end
