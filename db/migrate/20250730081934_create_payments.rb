class CreatePayments < ActiveRecord::Migration[8.0]
  def up
    create_table :payments do |t|
      # Match lsd_users.id (bigint unsigned)
      t.column :lsd_user_id, "bigint unsigned", null: false

      t.integer    :amount
      t.string     :currency
      t.string     :status
      t.string     :stripe_checkout_session_id, null: false
      t.string     :stripe_payment_intent_id
      t.json       :metadata

      t.timestamps
    end

    # Add the FK constraint
    add_foreign_key :payments,
                    :lsd_users,
                    column: :lsd_user_id,
                    name:   "fk_payments_lsd_users"

    # Index on the Stripe session ID for uniqueness
    add_index :payments,
              :stripe_checkout_session_id,
              unique: true,
              name:   "index_payments_on_stripe_checkout_session_id"
  end

  def down
    remove_index  :payments, name: "index_payments_on_stripe_checkout_session_id"
    remove_foreign_key :payments,
                       name:   "fk_payments_lsd_users"
    drop_table    :payments
  end
end
