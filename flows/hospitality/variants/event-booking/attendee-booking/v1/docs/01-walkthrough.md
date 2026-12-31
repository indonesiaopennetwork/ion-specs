# Hospitality Attendee Booking Variant v1 walkthrough

Start with the [Event Booking happy path](../../../../../patterns/event-booking/v1/docs/01-happy-path.md). These examples show what changes from that baseline. The message links open the exact request or callback. The paths and values describe the current draft fixtures.

## SC13 · Attendee-specific prices

The seller publishes separate adult and student admission offers. The buyer selects both and carries the student eligibility reference on the relevant Commitment.

[Full message sequence](scenarios/SC13.sequence.json) · [All wire payloads](../examples/attendee-specific-price/)

| Message and direction | What changes | JSON path | Sample value |
| --- | --- | --- | --- |
| [02 `on_discover`](../examples/attendee-specific-price/02_on_discover.json) · Discovery service → BAP | The student Offer declares the attendee class and its eligibility condition. | `message.catalogs[0].offers[1].offerAttributes.attendeeType` | `"STUDENT"` |
|  |  | `message.catalogs[0].offers[1].offerAttributes.eligibilityRequired` | `true` |
| [03 `select`](../examples/attendee-specific-price/03_select.json) · BAP → BPP | The buyer identifies the adult and student lines separately and supplies the student eligibility reference. | `message.contract.commitments[0].offer.offerAttributes.attendeeType` | `"ADULT"` |
|  |  | `message.contract.commitments[1].offer.offerAttributes.attendeeType` | `"STUDENT"` |
|  |  | `message.contract.commitments[1].commitmentAttributes.eligibilityRef` | `"ELIG-VERIFIED-1"` |

## SC14 · Corporate bulk booking

The bulk-booking example supplies named attendee references at checkout and assigns them to issued tickets.

[Full message sequence](scenarios/SC14.sequence.json) · [All wire payloads](../examples/corporate-bulk-booking/)

| Message and direction | What changes | JSON path | Sample value |
| --- | --- | --- | --- |
| [05 `init`](../examples/corporate-bulk-booking/05_init.json) · BAP → BPP | The Buyer App adds attendee references to the Commitment at checkout. | `message.contract.commitments[0].commitmentAttributes.attendeeRefs` | `["ATT-1","ATT-2"]` |
| [08 `on_confirm`](../examples/corporate-bulk-booking/08_on_confirm.json) · BPP → BAP | Each ticket carries its individual attendee reference. | `message.contract.performance[0].performanceAttributes.attendeeRef` | `"ATT-1"` |
|  |  | `message.contract.performance[1].performanceAttributes.attendeeRef` | `"ATT-2"` |

**Review note.** The wire example uses two attendees to demonstrate the mapping. It does not exercise a corporate quota breach.
