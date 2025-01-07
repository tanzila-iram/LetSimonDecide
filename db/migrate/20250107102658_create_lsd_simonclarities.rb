class CreateLsdSimonclarities < ActiveRecord::Migration[7.0]
  def up
    unless table_exists?(:lsd_simonclarities)
      create_table :lsd_simonclarities do |t|
        t.integer :sc_week, null: false
        t.string :sc_article_name, null: false
        t.text :sc_article_txt, null: false
        t.string :lang, null: false, default: "en-US"
        t.integer :default_clarity, null: false, default: 0

        t.timestamps
      end
    end
  end

  def down
    if table_exists?(:lsd_simonclarities)
      drop_table :lsd_simonclarities
    end
  end
end
