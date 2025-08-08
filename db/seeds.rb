# db/seeds.rb

monthly_id = ENV.fetch("MONTHLY_PLAN_PRICE_ID")
annual_id  = ENV.fetch("YEARLY_PLAN_PRICE_ID")

PaymentPlan.find_or_create_by!(stripe_price_id: monthly_id) do |plan|
  plan.name        = "Monthly"
  plan.interval    = "monthly"
  plan.price_cents = 10_00
  plan.currency    = "usd"
end

PaymentPlan.find_or_create_by!(stripe_price_id: annual_id) do |plan|
  plan.name        = "Annual"
  plan.interval    = "annual"
  plan.price_cents = 100_00
  plan.currency    = "usd"
end
