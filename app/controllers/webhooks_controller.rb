# app/controllers/webhooks_controller.rb
class WebhooksController < ActionController::API
  skip_before_action :verify_authenticity_token

  def stripe
    payload    = request.body.read
    sig_header = request.env['HTTP_STRIPE_SIGNATURE']
    event      = StripeService.new.construct_event(payload, sig_header)

    case event.type
    when 'checkout.session.completed'
      handle_checkout_completed(event.data.object)
    when 'payment_intent.succeeded'
      # optional: record direct PaymentIntent events
    end

    head :ok
  rescue JSON::ParserError, Stripe::SignatureVerificationError
    head :bad_request
  end

  private

  def handle_checkout_completed(session)
    payment = Payment.find_by!(stripe_checkout_session_id: session.id)
    payment.update!(
      status:                      :succeeded,
      stripe_payment_intent_id:    session.payment_intent,
      amount:                      session.amount_total,
      currency:                    session.currency
    )
    # e.g. send receipt email, notify user, etc.
  end
end
