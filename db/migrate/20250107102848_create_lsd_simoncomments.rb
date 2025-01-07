class CreateLsdSimoncomments < ActiveRecord::Migration[7.0]
  def up
    unless table_exists?(:lsd_simoncomments)
      create_table :lsd_simoncomments do |t|
        t.references :lsd_user, null: false, foreign_key: true # Foreign key to LsdUser
        t.string :sc_publicname, null: false
        t.text :sc_message, null: false
        t.string :state, null: false, default: "active"
        t.timestamp :sc_creationdate, null: false
        t.datetime :sc_updatedate
        t.integer :sc_ownersimon, null: false, default: 0
        t.string :locale, null: false, default: "en-US"

        t.timestamps
      end
    end
  end

  def down
    if table_exists?(:lsd_simoncomments)
      drop_table :lsd_simoncomments
    end
  end
end
