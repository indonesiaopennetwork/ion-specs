# Hospitality Cancellation Variant v1 walkthrough

Start with the [Event Booking happy path](../../../../../patterns/event-booking/v1/docs/01-happy-path.md). These examples show what changes from that baseline. The message links open the exact request or callback. The paths and values describe the current draft fixtures.

## SC25 · Buyer cancellation with refund preview

The buyer previews a cancellation, accepts the preview, then receives revocation and refund processing as separate outcomes.

[Full message sequence](scenarios/SC25.sequence.json) · [All wire payloads](../examples/refund-preview/)

| Message and direction | What changes | JSON path | Sample value |
| --- | --- | --- | --- |
| [11 `cancel`](../examples/refund-preview/11_cancel.json) · BAP → BPP | The buyer requests a preview for the selected ticket. | `context.try` | `true` |
|  |  | `message.contract.contractAttributes.change.ticketIds` | `["T1"]` |
| [12 `on_cancel`](../examples/refund-preview/12_on_cancel.json) · BPP → BAP | The seller shows the previewed refund without revoking admission. | `message.contract.contractAttributes.change.refundMinor` | `24000000` |
|  |  | `message.contract.contractAttributes.change.previewExpiresAt` | `"2027-02-01T14:10:00+07:00"` |
|  |  | `message.contract.performance[0].performanceAttributes.admissionState` | `"ACTIVE"` |
| [13 `cancel`](../examples/refund-preview/13_cancel.json) · BAP → BPP | The buyer accepts the proposal with commit mode. | `context.try` | `false` |
|  |  | `message.contract.contractAttributes.change.decision` | `"ACCEPTED"` |
| [14 `on_cancel`](../examples/refund-preview/14_on_cancel.json) · BPP → BAP | The seller revokes the ticket and starts processing its refund. | `message.contract.performance[0].performanceAttributes.admissionState` | `"REVOKED"` |
|  |  | `message.contract.consideration[0].considerationAttributes.refunds[0].state` | `"PROCESSING"` |

## SC26 · Restricted buyer cancellation

After booking, the seller rejects ordinary cancellation under the accepted terms.

[Full message sequence](scenarios/SC26.sequence.json) · [All wire payloads](../examples/cancellation-rejected/)

| Message and direction | What changes | JSON path | Sample value |
| --- | --- | --- | --- |
| [12 `on_cancel`](../examples/cancellation-rejected/12_on_cancel.json) · BPP → BAP | The callback carries a policy rejection as the business outcome. | `error.code` | `"POL_CANCELLATION_NOT_ALLOWED"` |
|  |  | `error.message` | `"Ordinary buyer cancellation not permitted under accepted terms"` |

## SC27 · Partial cancellation of individual tickets

The buyer cancels one of four independently issued tickets. The seller records partial cancellation, keeps the remaining tickets active, and refunds the selected ticket.

[Full message sequence](scenarios/SC27.sequence.json) · [All wire payloads](../examples/partial-ticket-cancellation/)

| Message and direction | What changes | JSON path | Sample value |
| --- | --- | --- | --- |
| [11 `cancel`](../examples/partial-ticket-cancellation/11_cancel.json) · BAP → BPP | The buyer previews cancellation for T1 only. | `context.try` | `true` |
|  |  | `message.contract.contractAttributes.change.ticketIds` | `["T1"]` |
| [14 `on_cancel`](../examples/partial-ticket-cancellation/14_on_cancel.json) · BPP → BAP | The booking stays partially active. The affected ticket and a retained ticket have different states. | `message.contract.contractAttributes.bookingState` | `"PARTIALLY_CANCELLED"` |
|  |  | `message.contract.performance[0].performanceAttributes.admissionState` | `"REVOKED"` |
|  |  | `message.contract.performance[1].performanceAttributes.admissionState` | `"ACTIVE"` |
|  |  | `message.contract.consideration[0].considerationAttributes.refunds[0].ticketIds` | `["T1"]` |
|  | The payment uses the same refund ID and reports execution progress. | `message.contract.settlements[0].settlementAttributes.refundEvents[0].id` | `"RF-SC27"` |
|  |  | `message.contract.settlements[0].settlementAttributes.refundEvents[0].status` | `"INITIATED"` |
| [18 `on_status`](../examples/partial-ticket-cancellation/18_on_status.json) · BPP → BAP | The seller later reports the completed refund. | `message.contract.consideration[0].considerationAttributes.refunds[0].amountMinor` | `24000000` |
|  |  | `message.contract.consideration[0].considerationAttributes.refunds[0].state` | `"COMPLETED"` |
|  | The payment records the cumulative amount returned in IDR. | `message.contract.settlements[0].settlementAttributes.refund.refundAmount` | `240000` |

## SC37 · No-show and used-ticket cancellation

One ticket was used and cannot be ordinarily cancelled. The unused ticket expires at the end of the event.

[Full message sequence](scenarios/SC37.sequence.json) · [All wire payloads](../examples/no-show-and-redeemed-ticket/)

| Message and direction | What changes | JSON path | Sample value |
| --- | --- | --- | --- |
| [14 `on_cancel`](../examples/no-show-and-redeemed-ticket/14_on_cancel.json) · BPP → BAP | The cancellation callback rejects the used ticket. | `error.code` | `"POL_CANCELLATION_NOT_ALLOWED"` |
|  |  | `error.message` | `"Ticket already redeemed"` |
| [16 `on_status`](../examples/no-show-and-redeemed-ticket/16_on_status.json) · BPP → BAP | Status distinguishes the redeemed ticket from the unused expired ticket. | `message.contract.performance[0].performanceAttributes.admissionState` | `"REDEEMED"` |
|  |  | `message.contract.performance[1].performanceAttributes.admissionState` | `"EXPIRED_UNUSED"` |

## SC39 · Cancellation competes with entry

The fixture shows redemption winning before ordinary cancellation. The seller reports that cancellation cannot proceed.

[Full message sequence](scenarios/SC39.sequence.json) · [All wire payloads](../examples/cancellation-races-with-entry/)

| Message and direction | What changes | JSON path | Sample value |
| --- | --- | --- | --- |
| [12 `on_status`](../examples/cancellation-races-with-entry/12_on_status.json) · BPP → BAP | The seller reports the ticket as redeemed before the cancellation attempt. | `message.contract.performance[0].performanceAttributes.admissionState` | `"REDEEMED"` |
|  |  | `message.contract.performance[0].performanceAttributes.usage[0].entries` | `1` |
| [14 `on_cancel`](../examples/cancellation-races-with-entry/14_on_cancel.json) · BPP → BAP | The seller rejects cancellation of the redeemed ticket. | `error.code` | `"POL_CANCELLATION_NOT_ALLOWED"` |
|  |  | `error.message` | `"Ticket already redeemed"` |

**Review note.** The static messages show one ordering. The runtime plan covers concurrent entry and cancellation.

## SC40 · Refund processing failure

Ticket revocation has completed, but a refund attempt initially fails. Later status reports completion against the same refund ID.

[Full message sequence](scenarios/SC40.sequence.json) · [All wire payloads](../examples/refund-processing-failure/)

| Message and direction | What changes | JSON path | Sample value |
| --- | --- | --- | --- |
| [16 `on_status`](../examples/refund-processing-failure/16_on_status.json) · BPP → BAP | The cancelled ticket stays revoked while its refund reports failure. | `message.contract.performance[0].performanceAttributes.admissionState` | `"REVOKED"` |
|  |  | `message.contract.consideration[0].considerationAttributes.refunds[0].refundId` | `"RF-SC40"` |
|  |  | `message.contract.consideration[0].considerationAttributes.refunds[0].state` | `"FAILED"` |
| [18 `on_status`](../examples/refund-processing-failure/18_on_status.json) · BPP → BAP | The same refund record later reports completion. | `message.contract.consideration[0].considerationAttributes.refunds[0].refundId` | `"RF-SC40"` |
|  |  | `message.contract.consideration[0].considerationAttributes.refunds[0].state` | `"COMPLETED"` |

## SC44 · Reconciliation after partial refund

After a partial refund, the Buyer App submits a settlement, the Seller App disputes the commission, and the Buyer App resubmits corrected figures.

[Full message sequence](scenarios/SC44.sequence.json) · [All wire payloads](../examples/reconciliation-after-partial-refund/)

| Message and direction | What changes | JSON path | Sample value |
| --- | --- | --- | --- |
| [14 `on_cancel`](../examples/reconciliation-after-partial-refund/14_on_cancel.json) · BPP → BAP | The cancellation starts processing the ticket-scoped refund. | `message.contract.consideration[0].considerationAttributes.refunds[0].scope` | `"TICKET"` |
|  |  | `message.contract.consideration[0].considerationAttributes.refunds[0].state` | `"PROCESSING"` |
| [19 `reconcile`](../examples/reconciliation-after-partial-refund/19_reconcile.json) · BAP → BPP | The Buyer App submits its initial commission and net-payable figures. | `message.contracts[0].settlements[0].settlementAttributes.commission.value` | `50000` |
|  |  | `message.contracts[0].settlements[0].settlementAttributes.netPayable.value` | `910000` |
| [20 `on_reconcile`](../examples/reconciliation-after-partial-refund/20_on_reconcile.json) · BPP → BAP | The Seller App reports the differences. | `message.contracts[0].settlements[0].settlementAttributes.commission.diffValue` | `10000` |
|  |  | `message.contracts[0].settlements[0].settlementAttributes.netPayable.diffValue` | `-10000` |
| [21 `reconcile`](../examples/reconciliation-after-partial-refund/21_reconcile.json) · BAP → BPP | The Buyer App resubmits the corrected figures. | `message.contracts[0].settlements[0].settlementAttributes.commission.value` | `60000` |
|  |  | `message.contracts[0].settlements[0].settlementAttributes.netPayable.value` | `900000` |
| [22 `on_reconcile`](../examples/reconciliation-after-partial-refund/22_on_reconcile.json) · BPP → BAP | The seller records accord on the corrected settlement. | `message.contracts[0].settlements[0].settlementAttributes.accord` | `true` |

**Review note.** All four reconciliation packets remain known Release 3 validation failures. The sequence illustrates the intended dispute and retry. The Release 3 API requires `message.phase`, `message.initiatedBy`, and `message.orderDate` in all four packets, plus `message.reconciliationStatus` in the two requests.
