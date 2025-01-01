class CreateLsdChecklistsFactorlists < ActiveRecord::Migration[7.0]
  def up
    unless table_exists?(:lsd_checklists_factorlists)
      create_table :lsd_checklists_factorlists, id: false do |t| # `id: false` since this is a join table
        t.references :lsd_checklist, null: false, foreign_key: true
        t.references :lsd_factorlist, null: false, foreign_key: true
      end

      # Add a unique index to ensure no duplicate entries
      add_index :lsd_checklists_factorlists, [ :lsd_checklist_id, :lsd_factorlist_id ], unique: true, name: 'index_checklists_factorlists_on_checklist_and_factor'
    end
  end

  def down
    drop_table :lsd_checklists_factorlists if table_exists?(:lsd_checklists_factorlists)
  end
end
