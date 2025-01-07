class CreateLsdScorefactortips < ActiveRecord::Migration[7.0]
  def up
    unless table_exists?(:lsd_scorefactortips)
      create_table :lsd_scorefactortips do |t|
        t.references :lsd_checklist, null: false, foreign_key: true # Foreign key to LsdChecklist
        t.string :sft_brieftip_en_us, null: false
        t.text :sft_tip_en_us, null: false
        t.string :sft_brieftip_es_mx, null: false
        t.text :sft_tip_es_mx, null: false

        t.timestamps
      end
    end
  end

  def down
    if table_exists?(:lsd_scorefactortips)
      drop_table :lsd_scorefactortips
    end
  end
end
