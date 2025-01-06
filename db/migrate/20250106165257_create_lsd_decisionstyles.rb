class CreateLsdDecisionstyles < ActiveRecord::Migration[7.0]
  def up
    unless table_exists?(:lsd_decisionstyles)
      create_table :lsd_decisionstyles do |t|
        t.references :lsd_user, null: false, foreign_key: true # Foreign key to LsdUser
        t.string :ds_questions, null: false
        t.string :ds_answers, null: false
        t.integer :ds_style, null: false, default: 0
        t.timestamps
      end
    end
  end

  def down
    if table_exists?(:lsd_decisionstyles)
      drop_table :lsd_decisionstyles
    end
  end
end
