# Hospitality Organiser Changes Variant v1 walkthrough

Start with the [Event Booking happy path](../../../../../patterns/event-booking/v1/docs/01-happy-path.md). These examples show what changes from that baseline. The message links open the exact request or callback. The paths and values describe the current draft fixtures.

## SC29 · Event cancellation

The Seller App sends an unsolicited event-cancellation update. The tickets are revoked and the refund is owed.

[Full message sequence](scenarios/SC29.sequence.json) · [All wire payloads](../examples/event-cancelled/)

| Message and direction | What changes | JSON path | Sample value |
| --- | --- | --- | --- |
| [11 `on_update`](../examples/event-cancelled/11_on_update.json) · BPP → BAP | The update identifies the organiser, the applied cancellation, the ticket state and the outstanding refund. | `message.contract.contractAttributes.change.kind` | `"ORGANISER_CANCEL"` |
|  |  | `message.contract.contractAttributes.change.initiator` | `"ORGANISER"` |
|  |  | `message.contract.contractAttributes.change.decision` | `"NOT_REQUIRED"` |
|  |  | `message.contract.performance[0].performanceAttributes.admissionState` | `"REVOKED"` |
|  |  | `message.contract.consideration[0].considerationAttributes.refunds[0].state` | `"OWED"` |

## SC30 · Postponement and buyer choice

The Seller App proposes a postponement. The buyer previews and accepts it, and the seller applies the proposed event revision.

[Full message sequence](scenarios/SC30.sequence.json) · [All wire payloads](../examples/postponement-and-buyer-choice/)

| Message and direction | What changes | JSON path | Sample value |
| --- | --- | --- | --- |
| [11 `on_update`](../examples/postponement-and-buyer-choice/11_on_update.json) · BPP → BAP | The unsolicited callback carries the proposed start time and a decision deadline. | `message.contract.contractAttributes.change.proposedSessions[0].startsAt` | `"2027-02-27T14:00:00+07:00"` |
|  |  | `message.contract.contractAttributes.change.previewExpiresAt` | `"2027-02-05T14:00:00+07:00"` |
|  |  | `message.contract.contractAttributes.change.applicationState` | `"PROPOSED"` |
| [12 `update`](../examples/postponement-and-buyer-choice/12_update.json) · BAP → BPP | The Buyer App asks to preview the known proposal. | `context.try` | `true` |
|  |  | `message.contract.contractAttributes.change.changeId` | `"CH-SC30"` |
| [14 `update`](../examples/postponement-and-buyer-choice/14_update.json) · BAP → BPP | The Buyer App sends acceptance in commit mode. | `context.try` | `false` |
|  |  | `message.contract.contractAttributes.change.decision` | `"ACCEPTED"` |
| [15 `on_update`](../examples/postponement-and-buyer-choice/15_on_update.json) · BPP → BAP | The seller confirms the new event revision and applied change. | `message.contract.contractAttributes.eventRevision` | `3` |
|  |  | `message.contract.contractAttributes.change.applicationState` | `"APPLIED"` |

## SC31 · Venue change with seating impact

A venue change also changes the seating layout. The proposal identifies the new venue and seats before the buyer accepts it.

[Full message sequence](scenarios/SC31.sequence.json) · [All wire payloads](../examples/venue-change-and-reseating/)

| Message and direction | What changes | JSON path | Sample value |
| --- | --- | --- | --- |
| [11 `on_update`](../examples/venue-change-and-reseating/11_on_update.json) · BPP → BAP | The seller gives the proposed venue and layout plus a replacement allocation. | `message.contract.contractAttributes.change.proposedSessions[0].venue.descriptor.name` | `"Jakarta Example Hall"` |
|  |  | `message.contract.contractAttributes.change.proposedSessions[0].venue.location.geo.coordinates` | `[106.845, -6.208]` |
|  |  | `message.contract.contractAttributes.change.proposedSessions[0].layoutRevision` | `"L2"` |
|  |  | `message.contract.contractAttributes.change.replacementAllocations[0].layoutRevision` | `"L2"` |
| [14 `update`](../examples/venue-change-and-reseating/14_update.json) · BAP → BPP | The Buyer App accepts the change in commit mode. | `context.try` | `false` |
|  |  | `message.contract.contractAttributes.change.decision` | `"ACCEPTED"` |
| [15 `on_update`](../examples/venue-change-and-reseating/15_on_update.json) · BPP → BAP | The seller applies the new revision. | `message.contract.contractAttributes.eventRevision` | `3` |
|  |  | `message.contract.contractAttributes.change.applicationState` | `"APPLIED"` |

## SC32 · Non-delivery or organiser insolvency

The seller reports event non-delivery and revokes the tickets. The refund remains an obligation.

[Full message sequence](scenarios/SC32.sequence.json) · [All wire payloads](../examples/non-delivery-or-insolvency/)

| Message and direction | What changes | JSON path | Sample value |
| --- | --- | --- | --- |
| [11 `on_update`](../examples/non-delivery-or-insolvency/11_on_update.json) · BPP → BAP | The update distinguishes a cancelled booking from a refund still owed. | `message.contract.contractAttributes.change.kind` | `"NON_DELIVERY"` |
|  |  | `message.contract.contractAttributes.bookingState` | `"CANCELLED"` |
|  |  | `message.contract.performance[0].performanceAttributes.admissionState` | `"REVOKED"` |
|  |  | `message.contract.consideration[0].considerationAttributes.refunds[0].state` | `"OWED"` |
