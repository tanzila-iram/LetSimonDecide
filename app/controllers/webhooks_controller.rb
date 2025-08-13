# app/controllers/webhooks_controller.rb
class WebhooksController < ActionController::API

  def stripe
    payload    = request.body.read
    sig_header = request.env['HTTP_STRIPE_SIGNATURE']
    # verify signature & parse JSON
    event = StripeService.new.construct_event(payload, sig_header)

    case event.type
    when 'checkout.session.completed'
      handle_checkout_completed(event.data.object)
    when 'invoice.payment_succeeded'
      # if you switch to subscription Checkout, handle renewals here
    when 'payment_intent.succeeded'
      # one–off payments, if you still use mode: 'payment'
    else
      Rails.logger.info "Unhandled Stripe event: #{event.type}"
    end

    head :ok
    rescue JSON::ParserError, Stripe::SignatureVerificationError => e
    Rails.logger.warn "Stripe webhook error: #{e.message}"
    head :bad_request
  end

  private

  def handle_checkout_completed(stripe_session)
    payment = Payment.find_by!(stripe_checkout_session_id: stripe_session.id)

    payment.update!(
      status:                   :succeeded,
      stripe_payment_intent_id: stripe_session.payment_intent,
      amount:                   stripe_session.amount_total,
      currency:                 stripe_session.currency
    )

    # e.g. send a receipt email, or unlock features
    # LsdMailer.payment_receipt(payment).deliver_later
  end
end
