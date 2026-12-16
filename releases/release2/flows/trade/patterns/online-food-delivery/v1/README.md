# online-food-delivery

Prepared food ordering, including restaurant and cloud kitchen providers; delivery and self pickup.

Reference profile. Reuse Storefront shared actions and applicable policies. See [R2 lifecycle rules](../../../R2-lifecycle-rules.md). No independent multi-provider contract.

See [common lifecycle rules](../../../R2-lifecycle-rules.md) and [common branches](../../../R2-branch-rules.yaml) for optional post-confirmation workflows.

Material preparation or delivery delays are appended to
`performanceAttributes.delayEvents[]` in the full `/on_status` snapshot without
changing the current Performance state. The event itself does not change payment
state or record consent. If `buyerActionRequired` is true, the buyer responds
separately through `/update` or `/cancel`.

## Cancellation around preparation

Each cancelled commitment is evaluated against the cancellation policy of its
offer and the current state of the Performance that names the commitment. For
`ion://policy/cancel.mto.nofee-before-prepare`, the first `PREPARING` state
closes the window inclusively. A cancellation is therefore allowed in
`PLANNED`, and rejected with `POL_CANCELLATION_NOT_ALLOWED` in `PREPARING`,
`READY`, and later states.

A `/cancel` preview and `/on_cancel` response with `context.try: true` use the
same eligibility and arithmetic as a committing cancellation but persist
nothing. The reference order is already paid: a cancellation in `PLANNED`
charges no `CANCELLATION_FEE`, refunds the full IDR 98,790 through
`IONPayment.refund`, and leaves both BAP and BPP allocations at zero. The
PREPARING preview and READY committing request demonstrate rejection without a
replacement contract snapshot. See the `cancel*_PLANNED.json`,
`cancel_preview_PREPARING.json`, and `cancel_READY.json` example pairs.

## Failed handover

`performanceAttributes.handoverAttempts[]` records both delivery and consumer
pickup attempts. Every entry identifies its channel, attempt number and time,
verification result, stable reason, and next action. A temporary failure uses
`DELIVERY_ATTEMPT_FAILED` or `PICKUP_ATTEMPT_FAILED` and provides `reattemptAt`.
A final failure uses `DELIVERY_FAILED` or `PICKUP_FAILED`; pickup-window expiry
is `PICKUP_FAILED` with reason `PICKUP_WINDOW_EXPIRED`, not a separate state.

The attempt never contains a usable OTP or pickup code. It may name retained
proof through `proofReference`. A final attempt links its policy-governed fee,
refund, replacement, or RTO through `financialEffect`; the amount remains in
the referenced consideration, payment refund event, or linked Performance.

## Prepared-food returns

Prepared-food offers use `ion://policy/return.prepared-food.none`. The policy
disables the ordinary physical-return flow while preserving support-based
partial/full refund, replacement, and redelivery remedies. A physical return
requires a different registered prepared-food policy that explicitly permits
it; none is included by this profile.
