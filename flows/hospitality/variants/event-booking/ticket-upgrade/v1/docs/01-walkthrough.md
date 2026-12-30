# Hospitality Ticket Upgrade Variant v1 walkthrough

Start with the [Event Booking happy path](../../../../../patterns/event-booking/v1/docs/01-happy-path.md). These examples show what changes from that baseline. The message links open the exact request or callback. The paths and values describe the current draft fixtures.

## SC28 · Upgrade to VIP

The buyer requests a VIP upgrade for one existing ticket. The seller previews a replacement and its extra price. A later commit applies the replacement, and the second ticket keeps its seat.

[Full message sequence](scenarios/SC28.sequence.json) · [All wire payloads](../examples/upgrade-to-vip/)

| Message and direction | What changes | JSON path | Sample value |
| --- | --- | --- | --- |
| [11 `update`](../examples/upgrade-to-vip/11_update.json) · BAP → BPP | The buyer requests a preview for T1. | `context.try` | `true` |
|  |  | `message.contract.contractAttributes.change.ticketIds` | `["T1"]` |
| [12 `on_update`](../examples/upgrade-to-vip/12_on_update.json) · BPP → BAP | The preview shows the replacement seat and additional charge. | `message.contract.contractAttributes.change.replacementAllocations[0].seatIds` | `["VIP1"]` |
|  |  | `message.contract.contractAttributes.change.additionalPayableMinor` | `30000000` |
|  |  | `message.contract.contractAttributes.change.applicationState` | `"PROPOSED"` |
| [13 `update`](../examples/upgrade-to-vip/13_update.json) · BAP → BPP | The buyer accepts the preview in commit mode. | `context.try` | `false` |
|  |  | `message.contract.contractAttributes.change.decision` | `"ACCEPTED"` |
| [14 `on_update`](../examples/upgrade-to-vip/14_on_update.json) · BPP → BAP | The seller reports the applied upgrade and unchanged second seat. | `message.contract.contractAttributes.change.applicationState` | `"APPLIED"` |
|  |  | `message.contract.performance[0].performanceAttributes.allocations[0].seatIds` | `["VIP1"]` |
|  |  | `message.contract.performance[1].performanceAttributes.allocations[0].seatIds` | `["A13"]` |
