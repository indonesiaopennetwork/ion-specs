# Release 2: Quantity-level allocation across multiple Performances

**Status:** Proposal for review; not normative or implemented.
**Baseline:** `main` snapshot `17df56c2bf9707f99751ff1ed24f35fe66185e0a` (Release 2 draft).

## Summary
Preserve existing multi-Performance support for separate commitments. Propose an optional typed allocation list on the ION Trade Performance extension associating commitment ID and quantity (use existing quantity conventions/units, not display strings). Candidate naming subject to review. Define relationship to commitmentIds, sum-of-allocations invariant, unallocated remainder, reallocation before dispatch and identity preservation after dispatch. Define independent status/tracking, aggregate completion across active quantities, cancellation/quantity reduction effects and when settlement is eligible. Avoid inventing a contract status enum unless a demonstrated need cannot be covered by existing states. No duplicate allocation or delivery beyond confirmed quantity.

## Current specification and gap
`flows/trade/variants/during-transaction/v1/README.md` already supports multiple Performance records linked by `commitmentIds`. TradePerformance supplies fulfillingLocationId and tracking attributes. A commitment ID reference does not by itself express how many units of a multi-unit commitment are allocated to each shipment.

## Changes
- `schema/extension/trade/TradePerformance/v1`, `TradeCommitment/v1`, `TradeContract/v1`, `TradePerformanceStates/v1`
- `flows/trade/variants/during-transaction/v1`; Trade status/track examples and rules/tests.

Paths beginning `schema/` or `flows/` refer to `releases/release2/`. For any accepted schema change, align authoritative attributes, generated schema, context, vocabulary, profile, examples, renderer metadata and README. Update errors and generated registries/checksums where needed.

## Compatibility and dependencies
Additive optional allocation; maintain existing commitmentIds interpretation for unsplit commitments. Coordinates with PR-03 and PR-04.

## Acceptance criteria and testing
- Different commitments in two shipments (existing support) remains valid.
- Same commitment quantity 3 allocated 2+1 across two Performances; deliver 2, remaining 1 stays open.
- Reject over-allocation, unknown commitment, invalid quantity and duplicate delivery.
- Reallocation of pending quantity, cancellation of remaining units, independent tracking and final completion tested.
- Settlement is not triggered prematurely by completion of only one shipment.

## Validation status
Proposal text reviewed against uploaded snapshot only. No schema, policy, flow or executable validation changes are included in this proposal. No conformance test has been run for the proposed behavior. Implementation must run `ruby tools/release/validate_release.rb releases/release2` and the external schema validator specified in CONTRIBUTING.md, including applicable Rego tests; record actual results and omissions.

## Checklist
- [x] Scope and proposed behavior documented
- [ ] Design and compatibility reviewed
- [ ] Normative artifacts implemented and aligned
- [ ] Positive/negative examples and conformance tests added
- [ ] Validation gate passed
- [ ] MAP-TITAN simulation aligned with accepted semantics
