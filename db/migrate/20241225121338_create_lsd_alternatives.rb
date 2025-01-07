class CreateLsdAlternatives < ActiveRecord::Migration[7.0]
  def up
    unless table_exists?(:lsd_alternatives)
      create_table :lsd_alternatives do |t|
        t.integer :lsd_checklist_id, null: false, foreign_key: true # Reference to LsdChecklist
        t.string :en_us
        t.string :es_mx
        t.integer :status, default: 1, null: false

        t.timestamps
      end

      # Optional: Add an index to the foreign key column for performance
      add_index :lsd_alternatives, :lsd_checklist_id
    end
  end

  def down
    if table_exists?(:lsd_alternatives)
      drop_table :lsd_alternatives
    end
  end
end
