# Hospitality Ticket Upgrade Variant v1 walkthrough

Start with the [Event Booking happy path](../../../../../patterns/event-booking/v1/docs/01-happy-path.md). These examples show what changes from that baseline. The message links open the exact request or callback. The paths and values describe the current draft fixtures.

## SC28 · Upgrade to VIP

The buyer requests a VIP upgrade for one existing ticket. The seller previews a replacement and its extra price. A later commit applies the replacement, and the second ticket keeps its seat.

[Full message sequence](scenarios/SC28.sequence.json) · [All wire payloads](../examples/upgrade-to-vip/)

| Message and direction | What changes | JSON path | Sample value |
| --- | --- | --- | --- |
| [02 `on_discover`](../examples/upgrade-to-vip/02_on_discover.json) · Discovery service → BAP | Discovery advertises a VIP Offer alongside the original one. | `message.catalogs[0].offers[1].id` | `"O2"` |
|  |  | `message.catalogs[0].offers[1].offerAttributes.admissionClass` | `"VIP"` |
| [11 `update`](../examples/upgrade-to-vip/11_update.json) · BAP → BPP | The buyer asks to price the desired upgrade of T1 using O2. | `context.try` | `true` |
|  |  | `message.contract.contractAttributes.change.ticketIds` | `["T1"]` |
|  |  | `message.contract.commitments[1].offer.id` | `"O2"` |
| [12 `on_update`](../examples/upgrade-to-vip/12_on_update.json) · BPP → BAP | The seller previews a complete proposal. CM1 retains A13 and CM2 proposes VIP1. | `message.contract.commitments[1].id` | `"CM2"` |
|  |  | `message.contract.commitments[1].commitmentAttributes.allocations[0].seatIds` | `["VIP1"]` |
|  | The upgrade quote prices CM2. | `message.contract.consideration[1].id` | `"C2"` |
|  |  | `message.contract.consideration[1].considerationAttributes.breakup[0].commitmentId` | `"CM2"` |
|  |  | `message.contract.consideration[1].considerationAttributes.totalAmount` | `300000` |
| [13 `update`](../examples/upgrade-to-vip/13_update.json) · BAP → BPP | The buyer accepts the same CM2 and price, binds the seller's preview with the request digest, and sends payment evidence. | `context.try` | `false` |
|  |  | `message.contract.contractAttributes.change.decision` | `"ACCEPTED"` |
|  |  | `message.contract.commitments[1].id` | `"CM2"` |
|  |  | `message.contract.settlements[1].considerationId` | `"C2"` |
|  |  | `message.contract.settlements[1].settlementAttributes.gatewayRef` | `"PAY-UP1"` |
| [14 `on_update`](../examples/upgrade-to-vip/14_on_update.json) · BPP → BAP | The seller reports the applied upgrade and unchanged second seat. | `message.contract.contractAttributes.change.applicationState` | `"APPLIED"` |
|  |  | `message.contract.commitments[1].commitmentAttributes.allocations[0].allocationState` | `"COMMITTED"` |
|  |  | `message.contract.performance[0].commitmentIds` | `["CM2"]` |
|  |  | `message.contract.performance[0].performanceAttributes.allocations[0].seatIds` | `["VIP1"]` |
|  |  | `message.contract.performance[1].performanceAttributes.allocations[0].seatIds` | `["A13"]` |

The preview presents a proposed allocation and a pending payment. T1's
original A12 entitlement remains in force until the seller verifies the
upgrade payment and applies the seat swap. The final callback returns the
new delivery reference for T1.
