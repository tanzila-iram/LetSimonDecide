# app/controllers/payments_controller.rb
class PaymentsController < ApplicationController
  # Ensure only signed-in users can create checkout sessions
  include AuthenticatedSystem
  skip_before_action :require_payment!  # so this endpoint itself doesn’t redirect back
  # POST /payments/create_checkout
  
  def create_checkout
    user = current_lsd_user || LsdUser.find(session[:user_id])
    puts "Creating checkout for user: #{user}"
    plan = PaymentPlan.find_by!(stripe_price_id: params[:price_id])

    # Stripe will replace {CHECKOUT_SESSION_ID} with the real session ID
    success = "#{lsd_decisions_url}?paid=true&session_id={CHECKOUT_SESSION_ID}"
    cancel  = payment_plans_url

    checkout_session = StripeService.new.create_checkout_session(
      user:        user,
      plan:        plan,
      success_url: success,
      cancel_url:  cancel
    )

    user.payments.create!(
      status:                     :pending,
      stripe_checkout_session_id: checkout_session.id,
      payment_plan:               plan
    )

    redirect_to checkout_session.url, allow_other_host: true
  end




  # GET /payments/success
  def success
    # ...
  end

  # GET /payments/cancel
  def cancel
    # ...
  end
end
