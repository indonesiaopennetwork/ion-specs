# Event Booking recovery and catalogue scenarios

Compare these cases with the [SC01 happy path](01-happy-path.md). Each table records the messages and fields that change. The sequence link shows the complete transaction.

## SC21 · Expired or abandoned hold

The hold expires without confirmation. The buyer queries the booking and receives a failed booking with an expired hold.

[Full message sequence](scenarios/SC21.sequence.json) · [All wire payloads](../examples/expired-or-abandoned-hold/)

| Message and direction | What changes | JSON path | Sample value |
| --- | --- | --- | --- |
| [08 `on_status`](../examples/expired-or-abandoned-hold/08_on_status.json) · BPP → BAP | The seller reports expiry on the Commitment and failure at booking level. | `message.contract.commitments[0].commitmentAttributes.hold.state` | `"EXPIRED"` |
|  |  | `message.contract.contractAttributes.bookingState` | `"FAILED"` |

**Review note.** The sequence ends at status. No ticket is issued in this fixture.

## SC23 · Sold out, limits and closed sales

The seller returns a business error at checkout when capacity is unavailable.

[Full message sequence](scenarios/SC23.sequence.json) · [All wire payloads](../examples/sold-out-limits-and-sales-window/)

| Message and direction | What changes | JSON path | Sample value |
| --- | --- | --- | --- |
| [06 `on_init`](../examples/sold-out-limits-and-sales-window/06_on_init.json) · BPP → BAP | The seller rejects the checkout request without returning a hold. | `error.code` | `"BIZ_QUANTITY_UNAVAILABLE"` |
|  |  | `error.message` | `"Requested capacity sold out"` |

**Review note.** This packet is the sold-out example. The runtime plan covers purchase limits and closed sales separately.

## SC33 · Payment failure before confirmation

Payment fails before confirmation. The seller releases the hold and reports the booking failure.

[Full message sequence](scenarios/SC33.sequence.json) · [All wire payloads](../examples/payment-failed-before-confirmation/)

| Message and direction | What changes | JSON path | Sample value |
| --- | --- | --- | --- |
| [08 `on_status`](../examples/payment-failed-before-confirmation/08_on_status.json) · BPP → BAP | The failure callback to status reports the payment, hold, and booking states. | `message.contract.consideration[0].considerationAttributes.paymentState` | `"FAILED"` |
|  |  | `message.contract.commitments[0].commitmentAttributes.hold.state` | `"RELEASED"` |
|  |  | `message.contract.contractAttributes.bookingState` | `"FAILED"` |

## SC34 · Payment succeeds but confirmation uncertain

The Buyer App has payment evidence but did not receive the confirmation callback. It looks up the booking to recover the outcome.

[Full message sequence](scenarios/SC34.sequence.json) · [All wire payloads](../examples/payment-succeeded-confirmation-uncertain/)

| Message and direction | What changes | JSON path | Sample value |
| --- | --- | --- | --- |
| [07 `confirm`](../examples/payment-succeeded-confirmation-uncertain/07_confirm.json) · BAP → BPP | The Buyer App sends its original confirmation with a payment reference. | `message.contract.consideration[0].considerationAttributes.paymentRef` | `"PAY1"` |
|  |  | `message.contract.contractAttributes.operationRef` | `"OP-SC34"` |
| [08 `status`](../examples/payment-succeeded-confirmation-uncertain/08_status.json) · BAP → BPP | The Buyer App queries the same contract. | `message.contract.id` | `"599c9b1d-1ec4-5584-af11-0d5434fb8e70"` |
| [09 `on_status`](../examples/payment-succeeded-confirmation-uncertain/09_on_status.json) · BPP → BAP | The seller returns a verified, confirmed booking with issued tickets. | `message.contract.consideration[0].considerationAttributes.paymentState` | `"VERIFIED"` |
|  |  | `message.contract.contractAttributes.bookingState` | `"CONFIRMED"` |
|  |  | `message.contract.performance[0].performanceAttributes.issuanceState` | `"ISSUED"` |

## SC35 · Payment arrives after hold expiry

Payment arrives after the hold expires. The seller rejects substitution and reports a refund tied to that payment attempt.

[Full message sequence](scenarios/SC35.sequence.json) · [All wire payloads](../examples/payment-after-hold-expiry/)

| Message and direction | What changes | JSON path | Sample value |
| --- | --- | --- | --- |
| [08 `on_confirm`](../examples/payment-after-hold-expiry/08_on_confirm.json) · BPP → BAP | The seller rejects the stale confirmation as a business error. | `error.code` | `"BIZ_QUOTE_EXPIRED_OR_CHANGED"` |
|  |  | `error.message` | `"Hold expired; identical capacity no longer available"` |
| [10 `on_status`](../examples/payment-after-hold-expiry/10_on_status.json) · BPP → BAP | The booking failed, but the captured payment is owed back for the marked attempt. | `message.contract.contractAttributes.bookingState` | `"FAILED"` |
|  |  | `message.contract.commitments[0].commitmentAttributes.hold.state` | `"EXPIRED"` |
|  |  | `message.contract.consideration[0].considerationAttributes.refunds[0].scope` | `"PAYMENT_ATTEMPT"` |
|  |  | `message.contract.consideration[0].considerationAttributes.refunds[0].attemptRef` | `"BOOK-SC35"` |
|  |  | `message.contract.consideration[0].considerationAttributes.refunds[0].state` | `"OWED"` |
| [12 `on_status`](../examples/payment-after-hold-expiry/12_on_status.json) · BPP → BAP | Status reports the refund completed without an active booking. | `message.contract.consideration[0].considerationAttributes.refunds[0].state` | `"COMPLETED"` |
|  |  | `message.contract.contractAttributes.bookingState` | `"FAILED"` |

## SC36 · Duplicate booking versus legitimate repeat

The buyer retries the same business operation. The seller returns the original booking and tickets.

[Full message sequence](scenarios/SC36.sequence.json) · [All wire payloads](../examples/duplicate-booking-recovery/)

| Message and direction | What changes | JSON path | Sample value |
| --- | --- | --- | --- |
| [07 `confirm`](../examples/duplicate-booking-recovery/07_confirm.json) · BAP → BPP | First confirmation identifies the business operation and payment. | `message.contract.contractAttributes.operationRef` | `"OP-SC36"` |
|  |  | `message.contract.consideration[0].considerationAttributes.paymentRef` | `"PAY1"` |
| [08 `on_confirm`](../examples/duplicate-booking-recovery/08_on_confirm.json) · BPP → BAP | First callback confirms the original ticket. | `message.contract.id` | `"d928d5d8-6f2e-5bee-9ae9-676159cbc757"` |
|  |  | `message.contract.performance[0].performanceAttributes.ticketId` | `"T1"` |
| [11 `confirm`](../examples/duplicate-booking-recovery/11_confirm.json) · BAP → BPP | Retry repeats the operation reference and payment reference. | `message.contract.contractAttributes.operationRef` | `"OP-SC36"` |
|  |  | `message.contract.consideration[0].considerationAttributes.paymentRef` | `"PAY1"` |
| [12 `on_confirm`](../examples/duplicate-booking-recovery/12_on_confirm.json) · BPP → BAP | The seller returns the same contract and ticket identity. | `message.contract.id` | `"d928d5d8-6f2e-5bee-9ae9-676159cbc757"` |
|  |  | `message.contract.performance[0].performanceAttributes.ticketId` | `"T1"` |

## SC41 · Direct seller versus marketplace BPP

Discovery identifies a marketplace Seller App and the organiser it represents. The existing booking sequence still applies.

[Full message sequence](scenarios/SC41.sequence.json) · [All wire payloads](../examples/direct-seller-and-marketplace/)

| Message and direction | What changes | JSON path | Sample value |
| --- | --- | --- | --- |
| [02 `on_discover`](../examples/direct-seller-and-marketplace/02_on_discover.json) · Discovery service → BAP | The Provider identifies the seller model. The Resource describes the event organiser. | `message.catalogs[0].provider.providerAttributes.sellerModel` | `"MARKETPLACE"` |
|  |  | `message.catalogs[0].resources[0].resourceAttributes.event.organiser.name` | `"Nusantara Events"` |

**Review note.** The [direct-seller catalogue fragment](scenarios/SC41.direct-seller-catalogue-fragment.json) carries `provider.providerAttributes.sellerModel = "DIRECT"`. This path starts at the fragment root. Inventory ownership and partitioning still need participant integration evidence.

## SC42 · Policy and category interpretation

The catalogue classifies the event and advertises terms. Checkout offers specific policy versions, and later cancellation is evaluated against the accepted terms.

[Full message sequence](scenarios/SC42.sequence.json) · [All wire payloads](../examples/policy-and-category-checks/)

| Message and direction | What changes | JSON path | Sample value |
| --- | --- | --- | --- |
| [02 `on_discover`](../examples/policy-and-category-checks/02_on_discover.json) · Discovery service → BAP | The Resource declares the CRC and the Offer names its cancellation policy. | `message.catalogs[0].resources[0].resourceAttributes.crc` | `"HSC-events"` |
|  |  | `message.catalogs[0].offers[0].offerAttributes.policies.cancellation.policyRef` | `"ion://policy/cancel.event.nonrefundable"` |
| [06 `on_init`](../examples/policy-and-category-checks/06_on_init.json) · BPP → BAP | The Contract records the offered policy snapshot. | `message.contract.contractAttributes.offeredPolicies[0].policyRef` | `"ion://policy/cancel.event.nonrefundable"` |
|  |  | `message.contract.contractAttributes.offeredPolicies[0].version` | `"1.0.0"` |
| [07 `confirm`](../examples/policy-and-category-checks/07_confirm.json) · BAP → BPP | The buyer identifies the accepted snapshot. | `message.contract.contractAttributes.acceptedPolicies[0].policyRef` | `"ion://policy/cancel.event.nonrefundable"` |
| [12 `on_cancel`](../examples/policy-and-category-checks/12_on_cancel.json) · BPP → BAP | The callback rejects cancellation under the terms. | `error.code` | `"POL_CANCELLATION_NOT_ALLOWED"` |
