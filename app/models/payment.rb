class Payment < ApplicationRecord
  # must match your foreign-key columns:
  belongs_to :lsd_user
  belongs_to :payment_plan

  enum :status, { pending: 'pending', succeeded: 'succeeded', failed: 'failed' }

  validates :stripe_checkout_session_id, presence: true, uniqueness: true

  # Allowlist Ransack searchable attributes
  def self.ransackable_attributes(auth_object = nil)
    %w[
      id
      lsd_user_id
      payment_plan_id
      amount
      currency
      status
      stripe_checkout_session_id
      stripe_payment_intent_id
      created_at
      updated_at
    ]
  end
  
end
