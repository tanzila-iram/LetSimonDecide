class CreateLsdChecklists < ActiveRecord::Migration[7.0]
  def up
    unless table_exists?(:lsd_checklists)
      create_table :lsd_checklists do |t|
        t.string :key, null: false # Key for identifying the checklist
        t.integer :flag, default: 0, null: false
        t.string :category_key, null: true
        t.integer :alternatives, null: false, foreign_key: true # Reference to LsdAlternative
        t.integer :factors, null: false, foreign_key: true # Reference to LsdFactorlist
        t.integer :resources, null: false, foreign_key: true # Reference to LsdResource
        t.string :grydz_script
        t.integer :state, default: 1, null: false
        t.text :factorcategories, default: ""

        t.timestamps
      end

      # Optional: Add indexes for frequently queried columns
      add_index :lsd_checklists, :category_key
    end
  end

  def down
    if table_exists?(:lsd_checklists)
      drop_table :lsd_checklists
    end
  end
end

