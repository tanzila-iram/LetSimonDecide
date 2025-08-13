class CreatePaymentPlans < ActiveRecord::Migration[8.0]
  def up
    create_table :payment_plans do |t|
      t.string  :name,            null: false
      t.string  :interval,        null: false      # e.g. "monthly" or "annual"
      t.integer :price_cents,     null: false
      t.string  :currency,        null: false, limit: 3
      t.string  :stripe_price_id, null: false

      t.timestamps
    end

    add_index :payment_plans, :stripe_price_id, unique: true
  end

  def down
    drop_table :payment_plans
  end
end
