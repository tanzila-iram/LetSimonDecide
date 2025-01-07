class CreateLsdFactorlists < ActiveRecord::Migration[7.0]
  def up
    unless table_exists?(:lsd_factorlists)
      create_table :lsd_factorlists do |t|
        t.string :lsd_factorcategories_ids, null: false # Space-separated category IDs
        t.string :en_us, null: false
        t.string :es_mx, null: false
        t.integer :status, default: 1, null: false

        t.timestamps
      end
    end
  end

  def down
    if table_exists?(:lsd_factorlists)
      drop_table :lsd_factorlists
    end
  end
end
