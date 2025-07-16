class IncreasePublicnameLength < ActiveRecord::Migration[8.0]
   def up
    change_column :lsd_userprofiles, :up_publicname, :string, limit: 255
  end

  def down
    change_column :lsd_userprofiles, :up_publicname, :string, limit: 20
  end
end
