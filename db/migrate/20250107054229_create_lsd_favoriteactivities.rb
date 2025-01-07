class CreateLsdFavoriteactivities < ActiveRecord::Migration[7.0]
  def up
    unless table_exists?(:lsd_favoriteactivities)
      create_table :lsd_favoriteactivities do |t|
        t.references :lsd_user, null: false, foreign_key: true # Foreign key to LsdUser
        t.string :fa_name, null: false
        t.integer :fa_importance, null: false, default: 1

        t.timestamps
      end
    end
  end

  def down
    if table_exists?(:lsd_favoriteactivities)
      drop_table :lsd_favoriteactivities
    end
  end
end
