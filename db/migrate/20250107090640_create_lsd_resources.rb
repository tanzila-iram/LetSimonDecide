class CreateLsdResources < ActiveRecord::Migration[7.0]
  def up
    unless table_exists?(:lsd_resources)
      create_table :lsd_resources do |t|
        t.references :lsd_checklist, null: false, foreign_key: true # Foreign key to LsdChecklist
        t.string :name, null: false
        t.string :resource, null: false
        t.integer :sponsor, default: 0, null: false

        t.timestamps
      end
    end
  end

  def down
    if table_exists?(:lsd_resources)
      drop_table :lsd_resources
    end
  end
end
