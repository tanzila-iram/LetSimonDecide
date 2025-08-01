# app/services/stripe_service.rb
class StripeService
  def initialize; end

  # Build a Checkout Session and return it
  def create_checkout_session(user:, plan:, success_url:, cancel_url:)
    Stripe::Checkout::Session.create(
      payment_method_types: ['card'],
      mode: 'payment',
      customer: user.stripe_customer_id!,
      line_items: [
        {
          price_data: {
            currency: plan.currency,
            unit_amount: plan.price_cents,          # in cents
            product_data: { name: plan.name }
          },
          quantity: 1
        }
      ],
      success_url: success_url,
      cancel_url:  cancel_url,
      metadata:   { lsd_user_id: user.id }
    )
  end

  # Verify and parse an incoming webhook event
  def construct_event(payload, sig_header)
    Stripe::Webhook.construct_event(
      payload,
      sig_header,
      ENV.fetch('STRIPE_WEBHOOK_SECRET')
    )
  end
end
