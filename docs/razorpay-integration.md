# Razorpay integration notes (Flutter)

Notes from integrating Razorpay payments in a production Flutter app
(LearningEcke, published on the Google Play Store). Generic examples only —
no keys, secrets, or company code.

## The flow that matters

1. **Create the order on your backend.** The app asks your server for an
   order; the server talks to Razorpay with the secret key and returns an
   `order_id`. The secret key never ships inside the app.
2. **Open checkout from the app** with the public key id, amount (in paise),
   currency, and the `order_id` from step 1.
3. **Handle the three callbacks** — success, error, and external wallet —
   and always clear/dispose the Razorpay instance when the screen closes,
   otherwise listeners leak and callbacks can fire twice.
4. **Verify on the backend.** A success callback in the app is not proof of
   payment. Send `payment_id`, `order_id`, and the signature to your server
   and verify the signature there before unlocking anything.
5. **Reconcile with webhooks.** If the app is killed mid-payment, the
   webhook is what tells your server the payment actually succeeded.

## Amounts and options

- Amount is always in the smallest currency unit: Rs. 499 = `49900` paise.
  Sending `499` charges Rs. 4.99 — the classic first-integration bug.
- Pass `prefill` (email/contact) to reduce typing, and `notes` for your own
  reference ids so payments are traceable in the dashboard.
- Keep the key id in config per environment: test key for debug builds,
  live key only in release builds.

## Failure handling in the UI

- User closes checkout (`PAYMENT_CANCELLED`): stay on the same screen, show
  a calm message, let them retry. Do not create a new order for every retry
  tap without thinking — reuse or deliberately replace the pending order.
- Payment fails (bank decline, network): show the reason if available and a
  retry button; the order can usually be retried.
- Success callback but verification pending: show a "confirming payment"
  state instead of instantly granting access; poll or wait for the backend.

## Testing

- Use test mode keys and Razorpay's test cards/UPI ids; never test with real
  money to "check if it works".
- Test the unhappy paths deliberately: cancel mid-checkout, kill the app
  during payment, airplane mode after paying, and double-tapping Pay
  (disable the button while checkout is opening).

## Interview points

- Why order creation and signature verification belong on the backend.
- Why webhooks, not the app callback, are the source of truth.
- Idempotency: the same success event arriving twice must not grant the
  purchase twice.
