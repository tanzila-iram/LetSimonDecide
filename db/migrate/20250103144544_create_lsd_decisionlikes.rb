class CreateLsdDecisionlikes < ActiveRecord::Migration[7.0]
  def up
    unless table_exists?(:lsd_decisionlikes)
      create_table :lsd_decisionlikes do |t|
        t.references :lsd_decision, null: false, foreign_key: true # Foreign key to LsdDecision
        t.references :lsd_user, null: false, foreign_key: true # Foreign key to LsdUser
        t.integer :dl_like, null: false, default: 0
        t.timestamp :dl_creationdate, null: false
        t.datetime :dl_updatedate

        t.timestamps
      end
    end
  end

  def down
    if table_exists?(:lsd_decisionlikes)
      drop_table :lsd_decisionlikes
    end
  end
end
