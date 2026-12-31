# Hospitality Mixed Allocation Variant v1 walkthrough

Start with the [Event Booking happy path](../../../../../patterns/event-booking/v1/docs/01-happy-path.md). These examples show what changes from that baseline. The message links open the exact request or callback. The paths and values describe the current draft fixtures.

## SC07 · Mixed allocation and basket

One basket contains two numbered seats and two general-admission places. The seller holds both commitments together.

[Full message sequence](scenarios/SC07.sequence.json) · [All wire payloads](../examples/seated-and-general-admission/)

| Message and direction | What changes | JSON path | Sample value |
| --- | --- | --- | --- |
| [03 `select`](../examples/seated-and-general-admission/03_select.json) · BAP → BPP | The first line names exact seats. The second asks for quantity from a general-admission pool. | `message.contract.commitments[0].commitmentAttributes.allocations[0].seatIds` | `["A12","A13"]` |
|  |  | `message.contract.commitments[1].commitmentAttributes.allocations[0].mode` | `"GENERAL_ADMISSION"` |
|  |  | `message.contract.commitments[1].commitmentAttributes.allocations[0].poolId` | `"POOL-GA"` |
|  |  | `message.contract.commitments[1].commitmentAttributes.allocations[0].admissions` | `2` |
| [06 `on_init`](../examples/seated-and-general-admission/06_on_init.json) · BPP → BAP | Both lines carry the same hold reference. The quote accounts for each line. | `message.contract.commitments[0].commitmentAttributes.hold.holdId` | `"H1"` |
|  |  | `message.contract.commitments[1].commitmentAttributes.hold.holdId` | `"H1"` |
|  |  | `message.contract.commitments[1].commitmentAttributes.allocations[0].allocationState` | `"HELD"` |
|  |  | `message.contract.consideration[0].considerationAttributes.breakup[1].commitmentId` | `"CM2"` |

**Review note.** The fixture shows a successful combined hold. The runtime plan covers failure of one pool and release of the whole basket.
