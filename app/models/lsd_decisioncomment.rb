class LsdDecisioncomment < ApplicationRecord
  belongs_to :lsd_decision, foreign_key: "lsd_decisions_id"
  
  validates :dc_owner, presence: false
  validates :dc_name, :dc_email, :dc_message, presence: true
  validates :dc_email, format: { with: URI::MailTo::EMAIL_REGEXP, message: "must be a valid email address" }
  validates :state, inclusion: { in: %w[active pending reported suspended], message: "%{value} is not a valid state" }
end
