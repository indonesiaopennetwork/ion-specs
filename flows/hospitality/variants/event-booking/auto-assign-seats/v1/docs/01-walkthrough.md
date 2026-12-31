# Hospitality Auto-Assigned Seats Variant v1 walkthrough

Start with the [Event Booking happy path](../../../../../patterns/event-booking/v1/docs/01-happy-path.md). These examples show what changes from that baseline. The message links open the exact request or callback. The paths and values describe the current draft fixtures.

## SC04 · Automatic adjacent seats

The buyer asks for adjacent seats. The Seller App selects the actual pair.

[Full message sequence](scenarios/SC04.sequence.json) · [All wire payloads](../examples/adjacent-seats/)

| Message and direction | What changes | JSON path | Sample value |
| --- | --- | --- | --- |
| [03 `select`](../examples/adjacent-seats/03_select.json) · BAP → BPP | The buyer states a preference and quantity on the Commitment allocation. | `message.contract.commitments[0].commitmentAttributes.allocations[0].mode` | `"AUTO_ASSIGN"` |
|  |  | `message.contract.commitments[0].commitmentAttributes.allocations[0].adjacentRequested` | `true` |
|  |  | `message.contract.commitments[0].commitmentAttributes.allocations[0].admissions` | `2` |
| [04 `on_select`](../examples/adjacent-seats/04_on_select.json) · BPP → BAP | The seller proposes the actual seats and identifies their layout revision. | `message.contract.commitments[0].commitmentAttributes.allocations[0].seatIds` | `["B12","B13"]` |
|  |  | `message.contract.commitments[0].commitmentAttributes.allocations[0].layoutRevision` | `"L1"` |
|  |  | `message.contract.commitments[0].commitmentAttributes.allocations[0].allocationState` | `"PROPOSED"` |
| [05 `init`](../examples/adjacent-seats/05_init.json) · BAP → BPP | Checkout requests a hold for the seller's proposed pair. | `message.contract.commitments[0].commitmentAttributes.allocations[0].seatIds` | `["B12","B13"]` |
| [06 `on_init`](../examples/adjacent-seats/06_on_init.json) · BPP → BAP | The seller holds the pair before payment. | `message.contract.commitments[0].commitmentAttributes.hold.holdId` | `"H1"` |
|  |  | `message.contract.commitments[0].commitmentAttributes.allocations[0].allocationState` | `"HELD"` |
