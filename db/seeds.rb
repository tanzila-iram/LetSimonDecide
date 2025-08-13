# db/seeds.rb
PLANS = [
  {env: "CORE_MONTHLY_PRICE_ID",                  name: "Core",        interval: "monthly",               usd: 14.99},
  {env: "CORE_ANNUAL_COMMIT_MONTHLY_PRICE_ID",    name: "Core",        interval: "annual_commit_monthly", usd:  9.99},
  {env: "CORE_ANNUAL_PREPAID_PRICE_ID",           name: "Core",        interval: "annual_prepaid",        usd:  107.92},

  {env: "PREMIUM_MONTHLY_PRICE_ID",               name: "Premium",     interval: "monthly",               usd: 74.99},
  {env: "PREMIUM_ANNUAL_COMMIT_MONTHLY_PRICE_ID", name: "Premium",     interval: "annual_commit_monthly", usd: 49.99},
  {env: "PREMIUM_ANNUAL_PREPAID_PRICE_ID",        name: "Premium",     interval: "annual_prepaid",        usd: 539.89},

  {env: "FULL_MONTHLY_PRICE_ID",                  name: "Full Access", interval: "monthly",               usd: 249.00},
  {env: "FULL_ANNUAL_COMMIT_MONTHLY_PRICE_ID",    name: "Full Access", interval: "annual_commit_monthly", usd: 165.99},
  {env: "FULL_ANNUAL_PREPAID_PRICE_ID",           name: "Full Access", interval: "annual_prepaid",        usd: 1792.68}
]

PLANS.each do |p|
  price_id = ENV[p[:env]]
  unless price_id.present?
    puts "⚠️  Skipping #{p[:name]} / #{p[:interval]} — missing ENV #{p[:env]}"
    next
  end

  plan = PaymentPlan.find_or_initialize_by(stripe_price_id: price_id)
  plan.assign_attributes(
    name:        p[:name],
    interval:    p[:interval],
    price_cents: (p[:usd] * 100).round,
    currency:    "usd"
  )
  plan.save!
  puts "✅ Upserted #{plan.name} / #{plan.interval} (#{plan.stripe_price_id}) — $#{p[:usd]}"
end
