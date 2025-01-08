class CreateLsdUserprofiles < ActiveRecord::Migration[7.0]
  def up
    unless table_exists?(:lsd_userprofiles)
      create_table :lsd_userprofiles, id: false do |t|
        t.bigint :id, null: false, primary_key: true # Shared primary key with LsdUser
        t.string :up_publicname, null: false
        t.string :up_firstname, null: false
        t.string :up_lastname, null: false
        t.string :up_language, null: false, default: "en-US"
        t.string :up_countrycode, null: false
        t.string :up_postalcode
        t.string :up_city
        t.string :up_gender
        t.date :up_birthday
        t.string :up_maritalstatus
        t.string :up_income
        t.string :up_education
        t.string :up_collegeyear
        t.string :up_occupation
        t.string :up_question
        t.string :up_answers
        t.integer :up_panelparticipate, null: false, default: 0
        t.string :up_promo_code

        t.timestamps
      end

      add_foreign_key :lsd_userprofiles, :lsd_users, column: :id, on_delete: :cascade
    end
  end

  def down
    if table_exists?(:lsd_userprofiles)
      drop_table :lsd_userprofiles
    end
  end
end
