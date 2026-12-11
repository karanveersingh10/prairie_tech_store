class PaymentsController < ApplicationController
  skip_forgery_protection only: :webhook

  def create
    order = Order.find(params[:order_id])

    if order.customer_id.present?
      unless customer_signed_in? && order.customer_id == current_customer.id
        redirect_to root_path, alert: "Please sign in with the account used for this order."
        return
      end
    elsif params[:token].blank? ||
          !ActiveSupport::SecurityUtils.secure_compare(order.checkout_token, params[:token])
      redirect_to root_path, alert: "Invalid order payment link."
      return
    end

    unless order.payment_status == "pending"
      redirect_to order_path(order), alert: "This order is not awaiting payment."
      return
    end

    stripe_session = Stripe::Checkout::Session.create(
      mode: "payment",
      payment_method_types: [ "card" ],
      line_items: [ {
        quantity: 1,
        price_data: {
          currency: "cad",
          unit_amount: (order.total * 100).round,
          product_data: { name: "Prairie Tech Store Order ##{order.id}" }
        }
      } ],
      metadata: { order_id: order.id.to_s },
      success_url: "#{order_url(order)}?token=#{order.checkout_token}&payment=success&session_id={CHECKOUT_SESSION_ID}",
      cancel_url: "#{order_url(order)}?token=#{order.checkout_token}"
    )

    order.update!(stripe_session_id: stripe_session.id)
    redirect_to stripe_session.url, allow_other_host: true
  rescue Stripe::StripeError => e
    redirect_to order_path(order), alert: "Stripe payment error: #{e.message}"
  end

  def webhook
    event = Stripe::Webhook.construct_event(
      request.body.read,
      request.env["HTTP_STRIPE_SIGNATURE"],
      ENV.fetch("STRIPE_WEBHOOK_SECRET")
    )

    case event.type
    when "checkout.session.completed", "checkout.session.async_payment_succeeded"
      stripe_session = event.data.object
      order = Order.find_by(id: stripe_session.metadata.order_id)

      if order && stripe_session.payment_status == "paid"
        order.with_lock do
          order.update!(
            payment_status: "paid",
            status: "processing",
            stripe_payment_intent_id: stripe_session.payment_intent.to_s
          )
        end
      end
    when "checkout.session.async_payment_failed"
      stripe_session = event.data.object
      order = Order.find_by(id: stripe_session.metadata.order_id)
      order&.update!(payment_status: "failed")
    end

    head :ok
  rescue JSON::ParserError, Stripe::SignatureVerificationError, KeyError
    head :bad_request
  end
end
