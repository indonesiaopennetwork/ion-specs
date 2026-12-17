# Trade Performance Extension — Overview

Fulfilment tracking attributes. What the BAP receives at each state transition.

## Performance purpose

`performancePurpose` identifies whether a Performance is the ordinary `FORWARD`
leg or a `RETURN`, `REPLACEMENT`, or `RTO` leg. It is optional; an omitted value
means `FORWARD`. Reverse and remedial legs also use `relatedPerformanceId` to
identify the forward Performance from which they originate.

## What gets added per state
- PACKED: nothing new (just state code)
- DISPATCHED: `trackingNumber`, `trackingUrl`, `estimatedDeliveryTime`, and `agent`
- OUT_FOR_DELIVERY: updated `estimatedDeliveryTime`; live location is carried by `Tracking.trackingAttributes`
- DELIVERED: inherited `proofOfDelivery`, optional `deliveryReceiptId`, contract status = COMPLETE

## installationScheduling
Declared capability is in `resource.installation` (does it need installation? does seller provide it?). This field carries the transaction-time appointment — `scheduledDate` + `notes`. Populated by BPP after on_confirm.

## Tracking vs status
`/on_status` carries durable performance state and execution facts. `/on_track`
carries transient position information in `Tracking.trackingAttributes`; live GPS
is not stored in `Performance.performanceAttributes`.

## Material delays

`delayEvents[]` preserves material estimate revisions in the full Performance
snapshot while the Performance remains in its current execution state. A delay
event is informational: it does not mutate payment state or imply consent. When
`buyerActionRequired` is true, the buyer responds separately through `/update`
or `/cancel`.

## Handover attempts

Delivery and self-pickup handovers are recorded in `handoverAttempts[]`. Failed
attempts carry a stable reason and next action; a reattempt or reschedule also
carries `reattemptAt`. Final failures reference the governing policy and the
consideration, refund event, replacement, or RTO that represents the effect.
Only the verification result or a retained proof reference is recorded—never a
usable OTP or pickup code.

## Stop contacts

Each entry in `stops` may carry a `contact` for the person at that pickup,
delivery, or intermediate stop. When present, the contact requires both `name`
and `phone`.
