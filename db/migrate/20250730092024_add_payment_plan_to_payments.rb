class AddPaymentPlanToPayments < ActiveRecord::Migration[8.0]
  def up
    add_column :payments, :payment_plan_id, :bigint, null: false
    add_foreign_key :payments, :payment_plans, column: :payment_plan_id
    add_index :payments, :payment_plan_id
  end

  def down
    remove_index :payments, :payment_plan_id
    remove_foreign_key :payments, column: :payment_plan_id
    remove_column :payments, :payment_plan_id
  end
end
