# Release 2: Delivery service selection and fulfillment-level charges

**Status:** Proposal for review; not normative or implemented.
**Baseline:** `main` snapshot `17df56c2bf9707f99751ff1ed24f35fe66185e0a` (Release 2 draft).

## Summary
Keep DELIVERY as the mode; propose an optional service identifier, display name, SLA and quoted charge, with selectable options communicated before confirm and the chosen option fixed in the confirmed Performance. Define an explicit charging model: existing per-order highest-fee rule by default; opt-in per-Performance charge for distinct shipments. Associate each charge with a stable Performance ID using a reviewed ION extension mechanism (title alone is insufficient). Do not modify vendored breakup schemas directly. In per-Performance mode sum selected charges only; alternative services are not payable. Define tax inclusion, finder fee exclusion, self-pickup zero charge, quote expiry, re-selection and refund treatment when one shipment is cancelled or already performed.

## Current specification and gap
`TradeConsideration/v1/attributes.yaml` defines `IONDeliveryFee` as amount only, with highest fee among ordered offers charged once per order for DELIVERY, retained through partial cancellation while items remain, refunded when none remain, and excluded from buyer finder fee base. `TradePerformance/v1` provides performanceMode and fulfillingLocationId. Service levels are not separate fulfillment modes.

## Changes
- `schema/extension/trade/TradeConsideration/v1`, `TradePerformance/v1`, `TradeOffer/v1`
- `flows/trade/variants/during-transaction/v1`, storefront pattern, cancellation variant
- Trade rules/tests; coordinate with PR-05 for allocations.

Paths beginning `schema/` or `flows/` refer to `releases/release2/`. For any accepted schema change, align authoritative attributes, generated schema, context, vocabulary, profile, examples, renderer metadata and README. Update errors and generated registries/checksums where needed.

## Compatibility and dependencies
Additive opt-in charging mode; new behavior must not override existing per-order rule. Requires agreement on delivery charge refund policy and PR-05 mapping.

## Acceptance criteria and testing
- Instant/Regular/Express selection: only chosen service contributes to on_confirm total.
- Existing single per-order charge unchanged for legacy contracts.
- Two independently chargeable Performances produce two uniquely associated lines; total equals their sum.
- Duplicate or unlinked charge, unselected option and self-pickup charge rejected.
- Partial cancellation refund tests for remaining shipment, cancelled shipment and already delivered shipment.

## Validation status
Proposal text reviewed against uploaded snapshot only. No schema, policy, flow or executable validation changes are included in this proposal. No conformance test has been run for the proposed behavior. Implementation must run `ruby tools/release/validate_release.rb releases/release2` and the external schema validator specified in CONTRIBUTING.md, including applicable Rego tests; record actual results and omissions.

## Checklist
- [x] Scope and proposed behavior documented
- [ ] Design and compatibility reviewed
- [ ] Normative artifacts implemented and aligned
- [ ] Positive/negative examples and conformance tests added
- [ ] Validation gate passed
- [ ] MAP-TITAN simulation aligned with accepted semantics
