# Hospitality Table Booking Variant v1 walkthrough

Start with the [Event Booking happy path](../../../../../patterns/event-booking/v1/docs/01-happy-path.md). These examples show what changes from that baseline. The message links open the exact request or callback. The paths and values describe the current draft fixtures.

## SC05 · Whole table purchase

One table purchase grants eight individual admissions. The Commitment describes the table and its child seats. Each ticket grants one seat.

[Full message sequence](scenarios/SC05.sequence.json) · [All wire payloads](../examples/whole-table/)

| Message and direction | What changes | JSON path | Sample value |
| --- | --- | --- | --- |
| [03 `select`](../examples/whole-table/03_select.json) · BAP → BPP | The buyer selects one table even though its allocation grants eight admissions. | `message.contract.commitments[0].commitmentAttributes.allocations[0].mode` | `"WHOLE_TABLE"` |
|  |  | `message.contract.commitments[0].commitmentAttributes.allocations[0].tableId` | `"T7"` |
|  |  | `message.contract.commitments[0].resources[0].quantity.unitQuantity` | `1` |
|  |  | `message.contract.commitments[0].commitmentAttributes.allocations[0].admissions` | `8` |
|  |  | `message.contract.commitments[0].commitmentAttributes.allocations[0].seatIds` | `["T7-1","T7-2","T7-3","T7-4","T7-5","T7-6","T7-7","T7-8"]` |
| [06 `on_init`](../examples/whole-table/06_on_init.json) · BPP → BAP | The seller holds the child seats as one allocation. | `message.contract.commitments[0].commitmentAttributes.allocations[0].allocationState` | `"HELD"` |
|  |  | `message.contract.commitments[0].commitmentAttributes.hold.holdId` | `"H1"` |
| [08 `on_confirm`](../examples/whole-table/08_on_confirm.json) · BPP → BAP | The first ticket carries one of the table's seats. | `message.contract.performance[0].performanceAttributes.allocations[0].mode` | `"TABLE_SEAT"` |
|  |  | `message.contract.performance[0].performanceAttributes.allocations[0].seatIds` | `["T7-1"]` |

## SC06 · Individual seats at a table

The buyer selects two seats at T7. Whole-table and individual-seat bookings draw on the same underlying seats.

[Full message sequence](scenarios/SC06.sequence.json) · [All wire payloads](../examples/individual-table-seats/)

| Message and direction | What changes | JSON path | Sample value |
| --- | --- | --- | --- |
| [03 `select`](../examples/individual-table-seats/03_select.json) · BAP → BPP | The Commitment names the table and selected child seats. | `message.contract.commitments[0].commitmentAttributes.allocations[0].mode` | `"TABLE_SEAT"` |
|  |  | `message.contract.commitments[0].commitmentAttributes.allocations[0].tableId` | `"T7"` |
|  |  | `message.contract.commitments[0].commitmentAttributes.allocations[0].seatIds` | `["T7-1","T7-2"]` |
| [06 `on_init`](../examples/individual-table-seats/06_on_init.json) · BPP → BAP | The seller holds the two requested seats. | `message.contract.commitments[0].commitmentAttributes.allocations[0].allocationState` | `"HELD"` |
|  |  | `message.contract.commitments[0].commitmentAttributes.allocations[0].admissions` | `2` |

**Review note.** The fixture shows a successful individual-seat booking. Contention between whole-table and individual-seat purchases still needs runtime coverage.
