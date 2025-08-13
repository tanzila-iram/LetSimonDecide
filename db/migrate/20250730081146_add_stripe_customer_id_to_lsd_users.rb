class AddStripeCustomerIdToLsdUsers < ActiveRecord::Migration[8.0]
  def change
    add_column :lsd_users, :stripe_customer_id, :string
  end
end
