class CreateLsdDecisions < ActiveRecord::Migration[7.0]
  def up
    unless table_exists?(:lsd_decisions)
      create_table :lsd_decisions do |t|
        t.references :lsd_user, null: false, foreign_key: true # Foreign key to LsdUser
        t.integer :d_language, null: false
        t.string :d_name, null: false
        t.references :lsd_checklist, null: false, foreign_key: true # Foreign key to LsdChecklist
        t.string :d_objective
        t.integer :d_importance, null: false
        t.timestamp :d_creationdate, null: false
        t.datetime :d_completedate
        t.integer :d_public, null: true
        t.datetime :d_publisheddate
        t.integer :d_selectedtools, null: false
        t.string :d_selectedtools_text
        t.integer :d_outcome, default: 0
        t.integer :d_bestoption, default: 0
        t.string :d_bestoption_tie
        t.integer :d_useragree, default: 2
        t.boolean :d_actionplan, default: false
        t.integer :d_seccioncomeback
        t.string :d_seccioncreated
        t.string :d_newselectedtool
        t.integer :d_factorflag, default: 0
        t.boolean :d_blocked, default: false
        t.text :d_comments
        t.integer :d_iphone, default: 0

        t.timestamps
      end
    end
  end

  def down
    if table_exists?(:lsd_decisions)
      drop_table :lsd_decisions
    end
  end
end
