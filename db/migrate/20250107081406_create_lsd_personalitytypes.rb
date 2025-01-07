class CreateLsdPersonalitytypes < ActiveRecord::Migration[7.0]
  def up
    unless table_exists?(:lsd_personalitytypes)
      create_table :lsd_personalitytypes do |t|
        t.references :lsd_user, null: false, foreign_key: true # Foreign key to LsdUser
        t.string :pt_dominanttype
        t.string :pt_alternativetype
        t.string :pt_tieparams

        t.timestamps
      end
    end
  end

  def down
    if table_exists?(:lsd_personalitytypes)
      drop_table :lsd_personalitytypes
    end
  end
end
