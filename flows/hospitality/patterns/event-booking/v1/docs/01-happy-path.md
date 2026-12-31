# Event ticketing happy flow for Release 3

SC01 books three unreserved, single-entry admissions for the Nusantara Music
Festival. All three are for session `S1`. The total is Rp450,000 in the example.
The Buyer App first gets a quote, then requests a hold at `init`, and pays
after the Seller App returns that hold.

This walkthrough shows the SC01 fields that introduce or change a business fact
at each step. Repeated transaction context, unchanged object fields, and
transport ACKs are omitted. Each `on_*` message is a separate business callback.
Paths and values show the current fixtures, including items still under
review. The paths start at the JSON payload root, and `[0]` means the first
element of an array. See the [full message sequence](SC01.sequence.json).

The seller has already published catalogue `CAT-SC01`, containing event
`EV-SC01` and offer `O1`. Catalogue publication is a separate seller-side
prerequisite. [Publish example](../examples/catalog_publish.json)

## 1. Discover events

### `discover` — Buyer App to Discovery Service

The Buyer App looks for event resources. SC01 searches by catalogue resource
category. [Request](../examples/discover.json)

| JSON path | Value | Meaning |
| --- | --- | --- |
| `message.intent.filters.type` | `"jsonpath"` | Filter expression language. |
| `message.intent.filters.expression` | `"$[?(@.resourceAttributes.crc == 'HSC-events')]"` | Find Events & Experiences resources. |

### `on_discover` — Discovery Service to Buyer App

The service returns the event and its admission offer. The **Resource** describes
the event and session. The **Offer** describes what a buyer would get and
under which terms. The catalogue identifies the Seller App for checkout.
SC01 gets its price at selection. [Callback](../examples/on_discover.json)

| JSON path | Value | Meaning |
| --- | --- | --- |
| `message.catalogs[0].bppId` | `"seller.example"` | Seller App responsible for this catalogue. |
| `message.catalogs[0].provider.id` | `"ORG1"` | Event organiser. |
| `message.catalogs[0].resources[0].id` | `"EV-SC01"` | Event resource identifier. |
| `message.catalogs[0].resources[0].descriptor.name` | `"Nusantara Music Festival"` | Event name for the buyer. |
| `message.catalogs[0].resources[0].resourceAttributes.event.sessions[0].sessionId` | `"S1"` | Bookable occurrence. |
| `message.catalogs[0].resources[0].resourceAttributes.event.sessions[0].startsAt` | `"2027-02-10T14:00:00+07:00"` | When that occurrence begins. |
| `message.catalogs[0].resources[0].resourceAttributes.event.organiser.name` | `"Nusantara Events"` | Event organiser displayed to the buyer. |
| `message.catalogs[0].resources[0].resourceAttributes.event.sessions[0].venue.descriptor.name` | `"Jakarta Example Arena"` | Display name of the venue for this session. |
| `message.catalogs[0].resources[0].resourceAttributes.event.sessions[0].venue.location.geo.coordinates` | `[106.827, -6.175]` | Venue longitude and latitude in GeoJSON order. |
| `message.catalogs[0].offers[0].id` | `"O1"` | Commercial offer the buyer can choose. |
| `message.catalogs[0].offers[0].resourceIds[0]` | `"EV-SC01"` | Event which the offer sells admission to. |
| `message.catalogs[0].offers[0].validity.startDate` | `"2026-12-01T00:00:00+07:00"` | Start of offer validity. |
| `message.catalogs[0].offers[0].validity.endDate` | `"2027-02-10T14:00:00+07:00"` | End of offer validity. |
| `message.catalogs[0].offers[0].offerAttributes.allocationMode` | `"GENERAL_ADMISSION"` | Capacity by quantity. |
| `message.catalogs[0].offers[0].offerAttributes.rights.sessionIds[0]` | `"S1"` | Session included in this offer. |
| `message.catalogs[0].offers[0].offerAttributes.rights.maxEntriesPerSession` | `1` | Single-entry offer. |
| `message.catalogs[0].offers[0].offerAttributes.policies.cancellation.policyRef` | `"ion://policy/cancel.event.until-48h"` | Published buyer-cancellation terms for the offer. |

## 2. Choose tickets and get a quote

### `select` — Buyer App to Seller App

The Buyer App creates a draft **Commitment** for three admissions under offer
`O1`. It carries forward the selected resource and offer from the catalogue.
The requested quantity and allocation belong to this basket line.
[Request](../examples/select.json)

| JSON path | Value | Meaning |
| --- | --- | --- |
| `message.contract.commitments[0].id` | `"CM1"` | Basket line identifier. |
| `message.contract.commitments[0].offer.id` | `"O1"` | Chosen commercial offer. |
| `message.contract.commitments[0].resources[0].quantity.unitQuantity` | `3` | Number of admissions requested for the event resource. |
| `message.contract.commitments[0].commitmentAttributes.allocations[0].sessionId` | `"S1"` | Session being requested under this line. |
| `message.contract.commitments[0].commitmentAttributes.allocations[0].admissions` | `3` | Admissions requested from that session pool. |
| `message.contract.commitments[0].commitmentAttributes.allocations[0].allocationState` | `"REQUESTED"` | Buyer request awaiting seller evaluation. |

### `on_select` — Seller App to Buyer App

The seller proposes an allocation and returns a quote with an expiry. The
quoted amount and breakdown live in **Consideration**. Quote references and
allocation state live on the **Commitment** in this candidate. At this point
capacity is still available to other buyers. [Callback](../examples/on_select.json)

| JSON path | Value | Meaning |
| --- | --- | --- |
| `message.contract.commitments[0].commitmentAttributes.allocations[0].allocationState` | `"PROPOSED"` | Seller's proposed allocation. |
| `message.contract.commitments[0].commitmentAttributes.quoteRef` | `"Q1"` | Quote to carry into checkout. |
| `message.contract.commitments[0].commitmentAttributes.quoteExpiresAt` | `"2027-02-01T14:05:00+07:00"` | Last valid time boundary for the proposal. |
| `message.contract.consideration[0].id` | `"C1"` | Identifier for the priced consideration. |
| `message.contract.consideration[0].considerationAttributes.currency` | `"IDR"` | Quote currency. |
| `message.contract.consideration[0].considerationAttributes.breakup[0].type` | `"BASE_PRICE"` | Base admission charge. |
| `message.contract.consideration[0].considerationAttributes.breakup[0].title` | `"General admission (3 tickets)"` | Buyer-facing explanation of the charge. |
| `message.contract.consideration[0].considerationAttributes.breakup[0].amount` | `450000` | Total for all three admissions in IDR. |
| `message.contract.consideration[0].considerationAttributes.breakup[0].commitmentId` | `"CM1"` | Identifies the Commitment this charge prices. |
| `message.contract.consideration[0].considerationAttributes.totalAmount` | `450000` | Total quote in IDR. |

## 3. Prepare checkout and hold capacity

### `init` — Buyer App to Seller App

The Buyer App takes quote `Q1` into checkout and asks the seller to hold the
quoted admissions. It supplies payment intent as `ion:IONPayment` on the core
Settlement. The session venue was already part of the event session at
discovery. [Request](../examples/init.json)

| JSON path | Value | Meaning |
| --- | --- | --- |
| `message.contract.commitments[0].commitmentAttributes.quoteRef` | `"Q1"` | Carried forward to identify the quote being taken into checkout. |
| `message.contract.settlements[0].considerationId` | `"C1"` | Links the draft payment record to the quoted charge. |
| `message.contract.settlements[0].settlementAttributes["@type"]` | `"ion:IONPayment"` | Buyer-facing payment declaration. |
| `message.contract.settlements[0].settlementAttributes.amount` | `450000` | Order payment amount in IDR. |
| `message.contract.settlements[0].settlementAttributes.method` | `"EWALLET"` | Payment method in this example. |
| `message.contract.settlements[0].settlementAttributes.collectedBy` | `"BAP"` | Buyer App collects payment in this example. |
| `message.contract.settlements[0].settlementAttributes.status` | `"PENDING"` | Payment has yet to be made. |

### `on_init` — Seller App to Buyer App

The seller atomically holds the three admissions. It adds a **Contract** ID,
a booking reference, and the policy snapshots for the buyer to review. The
hold is scoped to the **Commitment**. The **Contract** carries the booking
state and the set of terms offered for this transaction. The buyer can now pay,
while the hold remains valid. [Callback](../examples/on_init.json)

| JSON path | Value | Meaning |
| --- | --- | --- |
| `message.contract.commitments[0].commitmentAttributes.allocations[0].allocationState` | `"HELD"` | Seller has reserved the admissions. |
| `message.contract.commitments[0].commitmentAttributes.hold.holdId` | `"H1"` | Identifier for this inventory hold. |
| `message.contract.commitments[0].commitmentAttributes.hold.expiresAt` | `"2027-02-01T14:05:00+07:00"` | Hold expiry. Its value happens to match the quote expiry in SC01. |
| `message.contract.id` | `"564852c4-a737-5de5-89fc-af6dd3c5d85f"` | Seller-issued contract ID used later for status. |
| `message.contract.contractAttributes.bookingRef` | `"BOOK-SC01"` | Hospitality booking reference. |
| `message.contract.contractAttributes.bookingState` | `"PREPARED"` | Checkout is prepared and awaiting confirmation. |
| `message.contract.contractAttributes.offeredPolicies[0].policyRef` | `"ion://policy/cancel.event.until-48h"` | Cancellation policy being offered for the booking. |
| `message.contract.contractAttributes.offeredPolicies[0].version` | `"1.0.0"` | Version of the specific offered policy snapshot. Each snapshot also carries a digest. |
| `message.contract.contractAttributes.acceptedPolicies` | `[]` | The seller has yet to receive buyer acceptance. |

## 4. Accept, confirm and issue tickets

### `confirm` — Buyer App to Seller App

The Buyer App explicitly accepts the offered policy snapshots and submits its
payment evidence. It carries forward the contract and hold ID. The Seller App uses that ID to
look up the reserved basket, checks that the submitted selection matches,
and verifies payment before committing capacity. [Request](../examples/confirm.json)

| JSON path | Value | Meaning |
| --- | --- | --- |
| `message.contract.commitments[0].commitmentAttributes.hold.holdId` | `"H1"` | Identifies the reserved basket on the Seller App. |
| `message.contract.contractAttributes.acceptedPolicies[0].policyRef` | `"ion://policy/cancel.event.until-48h"` | Buyer accepts this cancellation policy snapshot along with the other offered terms. |
| `message.contract.contractAttributes.acceptedPolicies[0].version` | `"1.0.0"` | Matches the offered snapshot version and its accompanying digest. |
| `message.contract.settlements[0].settlementAttributes.gatewayRef` | `"PAY1"` | Synthetic payment provider reference submitted as evidence. |
| `message.contract.settlements[0].settlementAttributes.paidAt` | `"2027-02-01T14:00:32+07:00"` | Payment time in the fixture. |

### `on_confirm` — Seller App to Buyer App

The seller verifies payment and commits all three admissions. The **Contract**
becomes active. Each **Performance** entry describes one ticket and ties it to
the original commitment. SC01 issues three records, `T1`, `T2`, and `T3`.
[Callback](../examples/on_confirm.json)

| JSON path | Value | Meaning |
| --- | --- | --- |
| `message.contract.status.code` | `"ACTIVE"` | Beckn contract becomes active. |
| `message.contract.contractAttributes.bookingState` | `"CONFIRMED"` | Hospitality booking outcome. |
| `message.contract.commitments[0].commitmentAttributes.allocations[0].allocationState` | `"COMMITTED"` | Seller converted the hold to committed capacity. |
| `message.contract.settlements[0].settlementAttributes.status` | `"PAID"` | The Seller App reports PAID after independently verifying the payment for the linked Consideration. |
| `message.contract.performance[0].id` | `"T1"` | First ticket's Performance ID. |
| `message.contract.performance[0].commitmentIds[0]` | `"CM1"` | Basket line that this ticket fulfils. |
| `message.contract.performance[0].performanceAttributes.allocations[0].admissions` | `1` | One admission under this individual ticket. |
| `message.contract.performance[0].performanceAttributes.issuanceState` | `"ISSUED"` | Ticket issuance has succeeded. |
| `message.contract.performance[0].performanceAttributes.admissionState` | `"ACTIVE"` | This ticket can be used according to its admission terms. |
| `message.contract.performance[0].performanceAttributes.deliveryRef` | `"DEL1"` | Synthetic digital-delivery reference for T1. |

## 5. Read the current booking and ticket state

### `status` — Buyer App to Seller App

The Seller App uses `message.contract.id` to look up the booking. The core
Contract schema also requires `commitments`, so the Buyer App sends the last
Commitments it received from the Seller App for that Contract. In SC01
those are from `on_confirm`. The `on_status` callback supplies the current state.
[Request](../examples/status.json)

| JSON path | Value | Meaning |
| --- | --- | --- |
| `message.contract.id` | `"564852c4-a737-5de5-89fc-af6dd3c5d85f"` | Identifies the booking whose status is requested. |
| `message.contract.commitments[0].status.descriptor.code` | `"ACTIVE"` | Last Commitment state returned by the seller. |
| `message.contract.commitments[0].commitmentAttributes.allocations[0].allocationState` | `"COMMITTED"` | Last allocation state returned by the seller. |

### `on_status` — Seller App to Buyer App

SC01 returns the same business payload as `on_confirm`. The seller confirms
that the booking is still confirmed and all three tickets are still active.
This scenario ends before the venue checks any of the tickets at the gate.
[Callback](../examples/on_status.json)

| JSON path | Value | Meaning |
| --- | --- | --- |
| `message.contract.contractAttributes.bookingState` | `"CONFIRMED"` | Current seller-authoritative booking state, repeated from confirmation. |
| `message.contract.performance[0].performanceAttributes.admissionState` | `"ACTIVE"` | Current state of the first ticket, repeated from confirmation. |

## Field-placement decisions to review

1. **Keep published terms and accepted terms distinct.** The cancellation
   policy reference belongs on the Offer. The exact version offered and
   accepted for a booking belongs in the contract's policy snapshots. These
   serve different business purposes.
2. **Distinguish resource quantities and session admissions.** Core
   `resources[].quantity` records purchased Resource units. Each allocation's
   `admissions` records how many admissions that allocation covers for its
   session. In SC01 both values are `3`. A whole-table purchase can be one unit
   and cover eight admissions.
3. **Define settlement state.** The payment reference `PAY1` is carried by
   `IONPayment.gatewayRef`. The seller's confirmation says `message.contract.settlements[0].status`
   is `"COMPLETE"`. Check whether that status represents the buyer's payment,
   the discharge of obligations between apps, or both under this profile.
   SC01 records Rp450,000 in both the quote's `totalAmount` and the
   payment's `settlementAttributes.amount`.
4. **Check the missing billing data.** SC01 has no `message.contract.participants`
   at `init` or `confirm`. The maintained ION action descriptions call for
   participant billing details, even though the core Contract schema accepts
   a payload without a participants array. Confirm the minimum information
   needed for this bearer-ticket journey.
   [Init and Confirm action descriptions](../../../../../../releases/release3/schema/core/api/v2.0.0/ion-beckn.yaml)
