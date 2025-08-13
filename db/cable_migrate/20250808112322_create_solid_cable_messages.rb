class CreateSolidCableMessages < ActiveRecord::Migration[7.1]
  def change
    create_table :solid_cable_messages do |t|
      t.binary  :channel,  null: false, limit: 1024
      t.binary  :payload,  null: false, limit: 536_870_912 # 512 MB
      t.datetime :created_at, null: false
      t.integer :channel_hash, null: false, limit: 8 # BIGINT

      t.index :channel,       name: "index_solid_cable_messages_on_channel"
      t.index :channel_hash,  name: "index_solid_cable_messages_on_channel_hash"
      t.index :created_at,    name: "index_solid_cable_messages_on_created_at"
    end
  end
end
