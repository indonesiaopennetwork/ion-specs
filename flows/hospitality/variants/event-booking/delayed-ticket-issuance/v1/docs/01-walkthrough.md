# Hospitality Delayed Ticket Issuance Variant v1 walkthrough

Start with the [Event Booking happy path](../../../../../patterns/event-booking/v1/docs/01-happy-path.md). These examples show what changes from that baseline. The message links open the exact request or callback. The paths and values describe the current draft fixtures.

## SC19 · Delayed ticket delivery

Confirmation commits the booking while ticket issuance is pending. The buyer can query the same booking for completed issuance.

[Full message sequence](scenarios/SC19.sequence.json) · [All wire payloads](../examples/confirmed-with-tickets-pending/)

| Message and direction | What changes | JSON path | Sample value |
| --- | --- | --- | --- |
| [08 `on_confirm`](../examples/confirmed-with-tickets-pending/08_on_confirm.json) · BPP → BAP | The booking is confirmed and its first ticket is awaiting issuance. | `message.contract.contractAttributes.bookingState` | `"CONFIRMED"` |
|  |  | `message.contract.performance[0].performanceAttributes.ticketId` | `"T1"` |
|  |  | `message.contract.performance[0].performanceAttributes.issuanceState` | `"PENDING"` |
| [12 `on_status`](../examples/confirmed-with-tickets-pending/12_on_status.json) · BPP → BAP | Status reports the existing ticket as issued. | `message.contract.performance[0].performanceAttributes.ticketId` | `"T1"` |
|  |  | `message.contract.performance[0].performanceAttributes.issuanceState` | `"ISSUED"` |

## SC20 · Ticket generation failure

The seller retains the confirmed booking when ticket generation fails, then reports successful issuance for the same ticket.

[Full message sequence](scenarios/SC20.sequence.json) · [All wire payloads](../examples/ticket-issuance-retry/)

| Message and direction | What changes | JSON path | Sample value |
| --- | --- | --- | --- |
| [08 `on_confirm`](../examples/ticket-issuance-retry/08_on_confirm.json) · BPP → BAP | The callback distinguishes confirmed booking from failed issuance. | `message.contract.contractAttributes.bookingState` | `"CONFIRMED"` |
|  |  | `message.contract.performance[0].performanceAttributes.ticketId` | `"T1"` |
|  |  | `message.contract.performance[0].performanceAttributes.issuanceState` | `"ISSUE_FAILED"` |
| [12 `on_status`](../examples/ticket-issuance-retry/12_on_status.json) · BPP → BAP | The original ticket ID is now issued. | `message.contract.performance[0].performanceAttributes.ticketId` | `"T1"` |
|  |  | `message.contract.performance[0].performanceAttributes.issuanceState` | `"ISSUED"` |
