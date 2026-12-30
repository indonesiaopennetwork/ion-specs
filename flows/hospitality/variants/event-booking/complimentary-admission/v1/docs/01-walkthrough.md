# Hospitality Complimentary Admission Variant v1 walkthrough

Start with the [Event Booking happy path](../../../../../patterns/event-booking/v1/docs/01-happy-path.md). These examples show what changes from that baseline. The message links open the exact request or callback. The paths and values describe the current draft fixtures.

## SC11 · Complimentary ticket

The price is zero. The booking still holds and commits inventory, and the buyer confirms without payment evidence.

[Full message sequence](scenarios/SC11.sequence.json) · [All wire payloads](../examples/zero-payable-ticket/)

| Message and direction | What changes | JSON path | Sample value |
| --- | --- | --- | --- |
| [04 `on_select`](../examples/zero-payable-ticket/04_on_select.json) · BPP → BAP | The quote establishes a zero amount. | `message.contract.consideration[0].considerationAttributes.payableMinor` | `0` |
| [06 `on_init`](../examples/zero-payable-ticket/06_on_init.json) · BPP → BAP | The Seller App still holds an admission. | `message.contract.commitments[0].commitmentAttributes.allocations[0].allocationState` | `"HELD"` |
| [07 `confirm`](../examples/zero-payable-ticket/07_confirm.json) · BAP → BPP | Confirm carries the zero consideration and declares that payment is unnecessary. | `message.contract.consideration[0].considerationAttributes.payableMinor` | `0` |
|  |  | `message.contract.consideration[0].considerationAttributes.paymentState` | `"NOT_REQUIRED"` |
| [08 `on_confirm`](../examples/zero-payable-ticket/08_on_confirm.json) · BPP → BAP | The seller commits the allocation and issues the ticket. | `message.contract.commitments[0].commitmentAttributes.allocations[0].allocationState` | `"COMMITTED"` |
|  |  | `message.contract.performance[0].performanceAttributes.issuanceState` | `"ISSUED"` |

**Review note.** The candidate omits a Settlement payment record in confirm. Zero-payment conformance is an open review decision because the maintained ConfirmAction description expects payment evidence.
