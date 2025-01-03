class CreateLsdDecisionfactors < ActiveRecord::Migration[7.0]
  def up
    unless table_exists?(:lsd_decisionfactors)
      create_table :lsd_decisionfactors do |t|
        t.references :lsd_decision, null: false, foreign_key: true # Foreign key to LsdDecision
        t.string :df_name, null: false
        t.integer :df_importance, null: false, default: 0
        t.references :lsd_decisionfactorlist, null: false, foreign_key: { to_table: :lsd_factorlists } # Foreign key to LsdFactorlist

        t.timestamps
      end
    end
  end

  def down
    if table_exists?(:lsd_decisionfactors)
      drop_table :lsd_decisionfactors
    end
  end
end
