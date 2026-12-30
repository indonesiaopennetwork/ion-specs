# Exact-seat booking variant for Release 3

Compare SC03 with the [general-admission happy flow](../../../../../patterns/event-booking/v1/docs/01-happy-path.md).
One buyer books two seats, `A12` and `A13`, for session `S1` at the
Nusantara Awards. The general-admission example books three
units from a pool. The exact-seat example requests, holds and commits two
individually identified seats. The [agreed venue and layout rules](../variant.yaml)
still need to be reflected in the discovery fixture.

[SC03 full message sequence](scenarios/SC03.sequence.json)

## Discover and show the seats

SC03 uses the same `discover` event-category filter as the happy flow. In
`on_discover`, the Offer advertises exact-seat selection and the Resource's
session identifies the venue and layout revision.

| JSON path in `on_discover` | Sample value | Evidence |
| --- | --- | --- |
| `message.catalogs[0].offers[0].offerAttributes.allocationMode` | `"EXACT_SEAT"` | Current fixture |
| `message.catalogs[0].resources[0].resourceAttributes.event.sessions[0].venue.descriptor.name` | `"Jakarta Example Arena"` | Current fixture |
| `message.catalogs[0].resources[0].resourceAttributes.event.sessions[0].venue.location.geo.coordinates` | `[106.827, -6.175]` | Current fixture |
| `message.catalogs[0].resources[0].resourceAttributes.event.sessions[0].layoutRevision` | `"L1"` | Current fixture |
| `message.catalogs[0].resources[0].resourceAttributes.event.sessions[0].layoutRef` | `"https://seller.example/layouts/awards/L1"` | Illustrative link to add for the agreed seat-map rule |

The Buyer App reads the venue directly from the session. With a working
layout link for session `S1`, revision `L1`, it can present selectable IDs
such as `A12` and `A13`.
Availability remains the Seller App's responsibility. The illustrative URL is
a placeholder, and the seat map's document format is still open.
[SC03 discovery callback](../examples/numbered-seats/02_on_discover.json)

## Select and quote the exact pair

In `select`, the Buyer App places its requested seats on the
**Commitment allocation**. The Offer tells it the mode available for sale,
and the session layout describes the IDs. The allocation tells the seller
which two IDs this buyer wants. In `on_select`, the seller proposes
the same seats and quotes Rp600,000 in SC03.

| Action | JSON path | Current fixture value |
| --- | --- | --- |
| `select` | `message.contract.commitments[0].commitmentAttributes.allocations[0].mode` | `"EXACT_SEAT"` |
| `select` | `message.contract.commitments[0].commitmentAttributes.allocations[0].sessionId` | `"S1"` |
| `select` | `message.contract.commitments[0].commitmentAttributes.allocations[0].poolId` | `"POOL-EXACT_SEAT"` |
| `select` | `message.contract.commitments[0].commitmentAttributes.allocations[0].admissions` | `2` |
| `select` | `message.contract.commitments[0].commitmentAttributes.allocations[0].seatIds` | `["A12","A13"]` |
| `select` | `message.contract.commitments[0].commitmentAttributes.allocations[0].layoutRevision` | `"L1"` |
| `select` | `message.contract.commitments[0].commitmentAttributes.allocations[0].allocationState` | `"REQUESTED"` |
| `on_select` | `message.contract.commitments[0].commitmentAttributes.allocations[0].seatIds` | `["A12","A13"]` |
| `on_select` | `message.contract.commitments[0].commitmentAttributes.allocations[0].allocationState` | `"PROPOSED"` |
| `on_select` | `message.contract.consideration[0].considerationAttributes.payableMinor` | `60000000` |

The price uses the candidate's existing units. The quote does not grant
either seat. [SC03 select request](../examples/numbered-seats/03_select.json) · [SC03 quote](../examples/numbered-seats/04_on_select.json)

## Hold both seats, then issue one seat per ticket

At `init`, the Buyer App carries the quoted pair and revision forward. In
`on_init`, the seller holds those two exact seats together. If another
buyer has taken one, the exact pair cannot be held. Any alternative needs
a new selection accepted by the buyer before payment. The checkout timing
follows the agreed baseline. The buyer pays after the successful hold and
the Seller App verifies payment at confirmation.

| Action | JSON path | Current fixture value |
| --- | --- | --- |
| `init` | `message.contract.commitments[0].commitmentAttributes.allocations[0].seatIds` | `["A12","A13"]` |
| `on_init` | `message.contract.commitments[0].commitmentAttributes.hold.holdId` | `"H1"` |
| `on_init` | `message.contract.commitments[0].commitmentAttributes.allocations[0].allocationState` | `"HELD"` |
| `confirm` | `message.contract.commitments[0].commitmentAttributes.hold.holdId` | `"H1"` |
| `on_confirm` | `message.contract.commitments[0].commitmentAttributes.allocations[0].allocationState` | `"COMMITTED"` |
| `on_confirm` | `message.contract.performance[0].id` | `"T1"` |
| `on_confirm` | `message.contract.performance[0].performanceAttributes.allocations[0].seatIds` | `["A12"]` |
| `on_confirm` | `message.contract.performance[1].id` | `"T2"` |
| `on_confirm` | `message.contract.performance[1].performanceAttributes.allocations[0].seatIds` | `["A13"]` |

The **Commitment** retains the pair bought. Each **Performance** record
carries the seat granted by that specific ticket. `status` still looks up
the contract, and `on_status` reports the same ticket-to-seat mapping.
[SC03 hold](../examples/numbered-seats/06_on_init.json) · [SC03 confirmation](../examples/numbered-seats/08_on_confirm.json) · [SC03 status](../examples/numbered-seats/10_on_status.json)

## SC08 · Accessible seating

Starting from exact seating, the buyer asks for an accessible seat and companion seat in the same allocation.

[Full message sequence](scenarios/SC08.sequence.json) · [All wire payloads](../examples/accessible-and-companion-seats/)

| Message and direction | What changes | JSON path | Sample value |
| --- | --- | --- | --- |
| [03 `select`](../examples/accessible-and-companion-seats/03_select.json) · BAP → BPP | The exact-seat request adds an accessibility preference and identifies the accessible and companion IDs. | `message.contract.commitments[0].commitmentAttributes.allocations[0].accessibleRequested` | `true` |
|  |  | `message.contract.commitments[0].commitmentAttributes.allocations[0].accessibleSeatId` | `"A12"` |
|  |  | `message.contract.commitments[0].commitmentAttributes.allocations[0].companionSeatId` | `"A13"` |
| [06 `on_init`](../examples/accessible-and-companion-seats/06_on_init.json) · BPP → BAP | The seller holds the requested pair and preserves its accessible seating roles. | `message.contract.commitments[0].commitmentAttributes.allocations[0].allocationState` | `"HELD"` |
|  |  | `message.contract.commitments[0].commitmentAttributes.allocations[0].seatIds` | `["A12","A13"]` |
|  |  | `message.contract.commitments[0].commitmentAttributes.allocations[0].companionSeatId` | `"A13"` |

## SC22 · Concurrent seat conflict

Availability changes after quotation. At checkout another channel has taken seat A12, so the seller rejects the entire pair before the buyer pays.

[Full message sequence](scenarios/SC22.sequence.json) · [All wire payloads](../examples/concurrent-seat-conflict/)

| Message and direction | What changes | JSON path | Sample value |
| --- | --- | --- | --- |
| [05 `init`](../examples/concurrent-seat-conflict/05_init.json) · BAP → BPP | The Buyer App still requests the original pair. | `message.contract.commitments[0].commitmentAttributes.allocations[0].seatIds` | `["A12","A13"]` |
| [06 `on_init`](../examples/concurrent-seat-conflict/06_on_init.json) · BPP → BAP | The business callback reports the seat conflict. The nested cause in the fixture is marked draft. | `error.code` | `"BIZ_QUANTITY_UNAVAILABLE"` |
|  |  | `error.details.cause.code` | `"DRAFT_INVENTORY_CONFLICT"` |
|  |  | `error.details.cause.message` | `"Seat A12 unavailable"` |
