# Rezeh Marketplace and Merchant Backend Contract

## Product operating model

Rezeh is a multi-vendor marketplace. Merchants control their own inventory, preparation, packaging, riders and delivery. The platform coordinates discovery, checkout, order splitting, customer communication, platform fees, commission accounting and merchant settlements.

A cart containing items from several shops is converted into one customer-facing parent order and one independent merchant order per shop. A merchant can:
- Accept all requested items.
- Accept with proposed substitutions/removals. The affected merchant order waits for customer approval before fulfilment.
- Reject the merchant order.

Merchant order lifecycle:
`Needs review → Confirmed → Preparing → Out for delivery → Delivered`
Other terminal/exception states include `Rejected`, `Cancelled`, `Awaiting customer approval`, and `Refunded`. State transitions must be validated by trusted backend code, not by client-side buttons alone.

No separate Rezeh rider portal is part of the initial operating model. Merchants use their own riders and carry delivery operating costs.

## Shared data model (Firestore proposal)

This is a proposed contract, not deployed configuration. Confirm the Rezeh Firebase project before implementing or deploying it.

- `users/{uid}`: account profile and server-assigned role metadata.
- `merchants/{merchantId}`: legal/shop profile, owner UID, verification status, operating area, active flag, commercial agreement and payout destination reference.
- `merchants/{merchantId}/members/{uid}`: explicit merchant staff membership and scoped permissions.
- `products/{productId}`: merchant ID, name, category, description, image reference, price in integer paisa, stock quantity, availability and timestamps.
- `orders/{orderId}`: customer UID, delivery address snapshot, parent order status, item subtotal, customer-facing fee breakdown, totals and timestamps.
- `orders/{orderId}/merchantOrders/{merchantOrderId}`: merchant ID, item snapshots, merchant subtotal, merchant response, preparation/delivery status and customer-approval state.
- `orderEvents/{eventId}`: append-only actor, action, old/new state, timestamp and reason.
- `merchantLedger/{entryId}`: immutable debit/credit entries linked to delivered orders, commissions, refunds, adjustments and settlement batches.
- `settlements/{settlementId}`: merchant, period, ledger entry references, gross, deductions, net, payment reference and reconciliation status.

Prices, stock, commission, service fees, delivery fees, tax, refunds and settlement totals must be recomputed or validated on trusted backend services. Store money as integer minor units (PKR paisa) rather than floating-point values.

## Trusted backend operations

1. `createMarketplaceOrder`: require authenticated customer; re-read current products and merchant availability; validate quantities/prices; group cart lines by merchant; reserve inventory transactionally; create parent order and merchant child orders; calculate the authoritative fee snapshot.
2. `respondToMerchantOrder`: verify caller is an active member of that merchant; accept, reject, or submit proposed substitutions/removals. A changed basket must enter customer approval and must not be prepared until approval.
3. `approveOrderChanges`: verify the customer owns the parent order; apply approved changes and revalidate stock/pricing.
4. `advanceMerchantOrderStatus`: enforce the allowed state machine and record an immutable event.
5. `reconcileDeliveredOrder`: after delivery and the configured dispute/refund window, create immutable merchant/platform ledger entries.
6. `createWeeklySettlementBatch`: aggregate reconciled merchant balances, apply approved adjustments, and hand off to a payment provider. Record provider references and failures; never mark a payout paid before provider confirmation.

## Security boundaries

- Customers may read public active shop/product data and only their own orders.
- Merchants may read and act only on orders assigned to their merchant ID; membership must be checked server-side and in Security Rules.
- Merchants may write only their own catalogue and stock fields allowed by policy.
- Only trusted backend services may set authoritative totals, platform commission, fee calculations, ledger entries, settlement state, verification status and privileged roles.
- Admin access must use server-assigned claims/roles, audit events and least privilege.
- Never put service-account keys, private API tokens, signing keys or payment secrets in the public repository or client app.

## Commercial calculations

The previously agreed model is:
- Customer pays product subtotal plus applicable customer service/delivery fees.
- Merchant receives product sales less the merchant's agreed platform commission and applicable adjustments.
- Rezeh retains the platform service fee, agreed delivery margin, commission and merchant subscriptions.
- Merchant settlement is weekly after reconciliation.

The commission rate and any fee schedule are not established by the recovered code. The archived admin UI hard-codes 15% while the new merchant-portal preview illustrates 8%; both are placeholders. Production rates must be stored in a verified commercial agreement and enforced server-side. No production rate is assumed here.

## Configuration needed before live integration

- Confirm the Rezeh Firebase project ID and the registered Android/web app IDs.
- Add generated Firebase platform configuration through the normal FlutterFire setup; do not copy another project's configuration.
- Establish and test Firestore Security Rules and required indexes in the Firebase Emulator Suite.
- Select and configure a payment provider and merchant payout rail; use sandbox credentials in protected CI secrets.
- Confirm legal merchant onboarding, KYC, refund, cancellation and dispute policies.
