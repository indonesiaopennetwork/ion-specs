# Hospitality Section Admission Variant v1 walkthrough

Start with the [Event Booking happy path](../../../../../patterns/event-booking/v1/docs/01-happy-path.md). These examples show what changes from that baseline. The message links open the exact request or callback. The paths and values describe the current draft fixtures.

## SC02 · Section without numbered seats

The buyer chooses the West Stand and a quantity. The seller reserves two places in that section.

[Full message sequence](scenarios/SC02.sequence.json) · [All wire payloads](../examples/unassigned-section/)

| Message and direction | What changes | JSON path | Sample value |
| --- | --- | --- | --- |
| [03 `select`](../examples/unassigned-section/03_select.json) · BAP → BPP | The Commitment allocation records the requested section and quantity. | `message.contract.commitments[0].commitmentAttributes.allocations[0].mode` | `"SECTION_UNASSIGNED"` |
|  |  | `message.contract.commitments[0].commitmentAttributes.allocations[0].sectionId` | `"WEST"` |
|  |  | `message.contract.commitments[0].commitmentAttributes.allocations[0].admissions` | `2` |
| [06 `on_init`](../examples/unassigned-section/06_on_init.json) · BPP → BAP | The seller holds the requested places for checkout. | `message.contract.commitments[0].commitmentAttributes.allocations[0].sectionId` | `"WEST"` |
|  |  | `message.contract.commitments[0].commitmentAttributes.allocations[0].allocationState` | `"HELD"` |
| [08 `on_confirm`](../examples/unassigned-section/08_on_confirm.json) · BPP → BAP | Each issued ticket carries the section allocation. | `message.contract.performance[0].performanceAttributes.allocations[0].sectionId` | `"WEST"` |

**Review note.** A section grant identifies where the attendee can enter. The fixture promises no numbered seats.
