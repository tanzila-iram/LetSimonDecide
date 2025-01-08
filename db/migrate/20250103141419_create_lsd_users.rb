class CreateLsdUsers < ActiveRecord::Migration[7.0]
  def up
    unless table_exists?(:lsd_users)
      create_table :lsd_users do |t|
        t.string :login, null: false
        t.string :user_password, null: false
        t.string :salt, null: false
        t.string :user_email, null: false
        t.string :user_picture
        t.string :user_lang, null: false, default: "en-US" # enum
        t.string :user_role, null: false, default: "User" # enum
        t.string :user_hearaboutus # enum
        t.timestamp :user_creationdate, null: false
        t.datetime :user_activationdate
        t.datetime :user_updatedate
        t.string :user_sectioncomeback # enum
        t.string :activationcode
        t.string :state, null: false, default: "active"
        t.string :remember_token
        t.datetime :remember_token_expires_at
        t.integer :user_activation_notification_count, default: 0, null: false
        t.string :facebook_user_id

        t.timestamps
      end
    end
  end

  def down
    if table_exists?(:lsd_users)
      drop_table :lsd_users
    end
  end
end
