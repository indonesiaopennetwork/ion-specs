# Hospitality Session Booking Variant v1 walkthrough

Start with the [Event Booking happy path](../../../../../patterns/event-booking/v1/docs/01-happy-path.md). These examples show what changes from that baseline. The message links open the exact request or callback. The paths and values describe the current draft fixtures.

## SC15 · Recurring performance sessions

A recurring show offers multiple occurrences. The buyer chooses a numbered seat for the second occurrence.

[Full message sequence](scenarios/SC15.sequence.json) · [All wire payloads](../examples/recurring-sessions/)

| Message and direction | What changes | JSON path | Sample value |
| --- | --- | --- | --- |
| [02 `on_discover`](../examples/recurring-sessions/02_on_discover.json) · Discovery service → BAP | The Resource gives the second session's time and the Offer limits admission to that session. | `message.catalogs[0].resources[0].resourceAttributes.event.sessions[1].sessionId` | `"S2"` |
|  |  | `message.catalogs[0].resources[0].resourceAttributes.event.sessions[1].startsAt` | `"2027-02-10T21:00:00+07:00"` |
|  |  | `message.catalogs[0].offers[0].offerAttributes.rights.sessionIds` | `["S2"]` |
| [03 `select`](../examples/recurring-sessions/03_select.json) · BAP → BPP | The Commitment scopes the chosen seat to the selected occurrence and layout. | `message.contract.commitments[0].commitmentAttributes.allocations[0].sessionId` | `"S2"` |
|  |  | `message.contract.commitments[0].commitmentAttributes.allocations[0].seatIds` | `["A12"]` |
|  |  | `message.contract.commitments[0].commitmentAttributes.allocations[0].layoutRevision` | `"L1"` |

## SC16 · Multi-day pass versus day ticket

One multi-day offer grants admission across two sessions. Each pass must be backed by capacity in both.

[Full message sequence](scenarios/SC16.sequence.json) · [All wire payloads](../examples/multi-day-pass/)

| Message and direction | What changes | JSON path | Sample value |
| --- | --- | --- | --- |
| [02 `on_discover`](../examples/multi-day-pass/02_on_discover.json) · Discovery service → BAP | The Offer lists the sessions that the pass covers. | `message.catalogs[0].offers[0].offerAttributes.rights.sessionIds` | `["S1","S2"]` |
| [03 `select`](../examples/multi-day-pass/03_select.json) · BAP → BPP | The buyer requests allocations for both occurrences. | `message.contract.commitments[0].commitmentAttributes.allocations[0].sessionId` | `"S1"` |
|  |  | `message.contract.commitments[0].commitmentAttributes.allocations[0].admissions` | `3` |
|  |  | `message.contract.commitments[0].commitmentAttributes.allocations[1].sessionId` | `"S2"` |
|  |  | `message.contract.commitments[0].commitmentAttributes.allocations[1].admissions` | `3` |
| [06 `on_init`](../examples/multi-day-pass/06_on_init.json) · BPP → BAP | The seller holds both session allocations together. | `message.contract.commitments[0].commitmentAttributes.allocations[0].allocationState` | `"HELD"` |
|  |  | `message.contract.commitments[0].commitmentAttributes.allocations[1].allocationState` | `"HELD"` |
| [08 `on_confirm`](../examples/multi-day-pass/08_on_confirm.json) · BPP → BAP | An issued ticket grants admission for both sessions. | `message.contract.performance[0].performanceAttributes.rights.sessionIds` | `["S1","S2"]` |
