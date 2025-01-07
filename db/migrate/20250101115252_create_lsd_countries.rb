class CreateLsdCountries < ActiveRecord::Migration[8.0]
  def up
    unless table_exists?(:lsd_countries)
      create_table :lsd_countries do |t|
        t.string :key, null: false

        t.timestamps
      end
    end
  end

  def down
    if table_exists?(:lsd_countries)
      drop_table :lsd_countries
    end
  end
end
