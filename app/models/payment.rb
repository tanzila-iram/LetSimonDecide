class Payment < ApplicationRecord
  # must match your foreign-key columns:
  belongs_to :lsd_user
  belongs_to :payment_plan

  enum :status, { pending: 'pending', succeeded: 'succeeded', failed: 'failed' }

  validates :stripe_checkout_session_id, presence: true, uniqueness: true
end
