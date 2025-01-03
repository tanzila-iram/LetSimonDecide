class CreateLsdDecisioncomments < ActiveRecord::Migration[7.0]
  def up
    unless table_exists?(:lsd_decisioncomments)
      create_table :lsd_decisioncomments do |t|
        t.references :lsd_decision, null: false, foreign_key: true # Foreign key to LsdDecision
        t.string :dc_name, null: false
        t.string :dc_email, null: false
        t.text :dc_message, null: false
        t.string :state, default: "pending"
        t.timestamp :dc_creationdate, null: false
        t.datetime :dc_updatedate
        t.references :dc_owner, null: false, foreign_key: { to_table: :lsd_users } # Reference to LsdUser

        t.timestamps
      end
    end
  end

  def down
    if table_exists?(:lsd_decisioncomments)
      drop_table :lsd_decisioncomments
    end
  end
end
