# trade/performance/v1

Fulfilment execution attributes — selected origin, mode, service level,
execution-leg purpose, shipment identifier, material delay events, handover
attempts, assigned agent, return QC details, SLA breaches, verification outcome,
and package facts.

## Attaches to
`beckn:Performance.performanceAttributes`

## Performance purpose

`performancePurpose` distinguishes the ordinary forward leg from reverse and
remedial legs. Its values are `FORWARD`, `RETURN`, `REPLACEMENT`, and `RTO`.
The field is optional: omission is exactly equivalent to `FORWARD`, preserving
existing Release 3 payloads. A return, replacement, or RTO Performance supplies
the corresponding purpose and uses `relatedPerformanceId` to identify its
original forward Performance.

## Performance modes
| Mode | Description |
|---|---|
| DELIVERY | Logistics delivers to buyer address |
| SELF_PICKUP | Buyer collects from seller location |
| SERVICE | Provider performs a service |
| DINE_IN | For restaurant orders consumed on premises |
| CURBSIDE | Buyer drives to pickup, seller brings to car |

`fulfillingLocationId` identifies the Provider operating location selected for
this Performance. It is performance-level because one Contract may be fulfilled
through multiple execution units and locations.

## Service levels

`serviceLevel` identifies the delivery-speed or scheduling class of a
Performance. It uses the same enum as LogisticsOffer's ServiceDefinition:
`ECONOMY`, `STANDARD`, `EXPRESS`, `SAME_DAY`, `NEXT_DAY`, and `SCHEDULED`.

When `on_select` returns multiple performances offering DELIVERY with the same
`commitmentIds`, they are mutually exclusive fulfilment options. Each option has
a unique Performance `id`, a `serviceLevel`, and its applicable `sla`; its
`supportedPerformanceModes` identifies DELIVERY without prematurely selecting
the mode. The BAP selects an option in `init` by returning that Performance `id`
with `performanceMode: DELIVERY`. From `init` onward, the array contains
selected executable performances rather than the unselected alternatives.

## State machine reference
States are defined in `releases/release3/schema/extension/trade/TradePerformanceStates/v1/states.yaml`.
Do not redefine state codes in flow files — always reference the canonical states.

## SLA
SLA `unitBasis` options:
- `ORDER_CONFIRMATION` — countdown from when buyer confirms
- `SHIPMENT` — countdown from when package is dispatched
- `PAYMENT_RECEIPT` — countdown from payment confirmation

## Material delays

`delayEvents[]` records a material revision to a preparation-ready or delivery
estimate without changing the current Performance state. Routine ETA
recalculation updates the current estimate without creating an event. Later full
Performance snapshots retain earlier events, and each event has a stable `id` so
receivers can suppress duplicate notifications.

`newEstimate` is the revised absolute completion time for the estimate named by
`affectedEstimate`. When `affectedEstimate` is `DELIVERY`, it agrees with the
current `estimatedDeliveryTime`. An event does not by itself change payment
state or record buyer consent. If `buyerActionRequired` is true, the buyer sends
a separate `/update` or `/cancel` request.

## Handover attempts

`handoverAttempts[]` is the retained audit trail for delivery and consumer
pickup handovers. Its core numbering, timestamp, outcome, reason, deadline, and
proof-reference semantics align with LogisticsPerformance `DeliveryAttempt`.
Trade adds the handover channel, verification result, explicit next action, and
references to the resulting financial or fulfilment artifact.

Failed and expired attempts require `reasonCode`. `REATTEMPT` and `RESCHEDULE`
require `reattemptAt`. A final attempt uses `financialEffect` to link a fee,
refund event, replacement, or RTO without copying its amount. A usable OTP,
pickup code, identity number, or other credential is never carried in an
attempt; implementations record only the verification result and an optional
`proofReference`.

## Installation scheduling
`resource.installation` declares capability (does it need installation? does seller provide it?).
`performance.installationScheduling` carries the transaction-time appointment (scheduledDate, notes).

## ION-specific refinements

- `ageVerification.method` carries the KTP-, SIM-, passport-, selfie-, or
  biometric-aware verification method.
- `stops[].location.geo` uses Beckn GeoJSON geometry.
- `stops[].location.address` uses the closed Beckn Address shape.
- `stops[].location.ionAddressAttributes` adds Indonesian administrative
  subdivisions without modifying the Beckn Address object.
- `stops[].contact` identifies the contact person at that stop and requires both
  `name` and `phone`.

## Implementation guidance

The following fields are implementation guidance rather than normative Release 3
requirements:

- `performanceMode`
- `performanceState`

This is not a normative Release 3 requirement. Per-step requirements must come
from Trade flow material included in the release.

## Examples

- [`examples/standard-delivery-performance.json`](examples/standard-delivery-performance.json)
  — the selected paid standard-delivery option.
- [`examples/free-delivery-performance.json`](examples/free-delivery-performance.json)
  — a second fulfilment allocation with no additional delivery charge.
- [`examples/food-delivery-performance.json`](examples/food-delivery-performance.json)
  — prepared-food preparation and delivery estimates.
- [`examples/rto-performance.json`](examples/rto-performance.json) — an RTO
  execution leg linked to its original Performance.
- [`examples/failed-handover.json`](examples/failed-handover.json) — an audited
  failed handover attempt and its next action.

## Per-step required fields

The Release 3 [Storefront pattern](../../../../../flows/trade/patterns/storefront/v1/pattern.yaml)
lists the required fields at each included API step.

## Used in

[Release 3 Trade flow](../../../../../flows/trade/README.md) — used by Storefront v1.

## Common rejection reasons

See the shared [Trade error registry](../../../../../../../errors/README.md) for the
error codes included in this release.

## Changelog

| Version | Date | Summary |
|---|---|---|
| v1 | 2026-06-02 | Initial release |
| v1 | 2026-11-16 | Added the required name and phone structure for `stops[].contact` |
| v1 | 2026-12-10 | Added aligned delivery service levels and option-selection semantics |
| v1 | 2026-12-16 | Added auditable material delay events without introducing a DELAYED state |
| v1 | 2026-12-16 | Added delivery and self-pickup handover attempts with linked resolution artifacts |
| v1 | 2026-12-16 | Added optional execution-leg purpose; omission remains equivalent to a forward Performance |
