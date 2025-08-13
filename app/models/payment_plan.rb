# app/models/payment_plan.rb
class PaymentPlan < ApplicationRecord
  has_many :payments, dependent: :nullify

  def price
    price_cents / 100.0
  end
end
