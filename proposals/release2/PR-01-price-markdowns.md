# Release 2: Standardise direct price markdowns on existing Offers

**Status:** Proposal for review; not normative or implemented.
**Baseline:** `main` snapshot `17df56c2bf9707f99751ff1ed24f35fe66185e0a` (Release 2 draft).

## Summary
Specify a Trade profile convention: a simple per-unit markdown retains the existing Offer ID, publishes the original unit price and a negative discount component, and publishes the effective selling price. For a single unit with no separate tax or shipping component: UNIT=1,000,000 IDR; DISCOUNT=-100,000 IDR; price.value=900,000 IDR. The buyer can render 1,000,000 struck through, 900,000 payable and 10% savings. Distinguish catalogue gross prices from transaction `BASE_PRICE`/`DISCOUNT` breakup and avoid double-counting taxes or discounts. Freeze committed price at confirmation; subsequent catalogue changes do not retrospectively change confirmed commitments. Conditional benefits belong to PR-02, not this markdown convention.

## Current specification and gap
The vendored `PriceSpecification/2.0/attributes.yaml` defines `UNIT`, `DISCOUNT`, currency, value and description but does not prescribe markdown arithmetic. `TradeCommitment/v1/attributes.yaml` already defines `price` and `originalPrice` (pre-discount price for display and audit). No new Offer or field is needed for an unconditional reduction.

## Changes
- `schema/vendored/beckn/schemas/PriceSpecification/2.0/attributes.yaml` (reference only; do not modify)
- `schema/extension/trade/TradeOffer/v1`, `TradeCommitment/v1`, `TradeConsideration/v1`
- Trade storefront catalogue and select/init/confirm examples; Trade rules/tests.

Paths beginning `schema/` or `flows/` refer to `releases/release2/`. For any accepted schema change, align authoritative attributes, generated schema, context, vocabulary, profile, examples, renderer metadata and README. Update errors and generated registries/checksums where needed.

## Compatibility and dependencies
Additive clarification; existing offers without markdown components remain valid. Confirm whether signed component arithmetic needs an opt-in profile to avoid changing legacy meanings.

## Acceptance criteria and testing
- Existing Offer ID retained; no separate promotion Offer.
- Correct buyer display and arithmetic for 10%, fixed reduction, no reduction and multiple units.
- Reject inconsistent currency, negative effective price or mismatched component totals under the defined convention.
- Tax-inclusive and separately stated tax examples reconcile to the confirmed amount.
- Cancellation refunds use committed prices, not the current catalogue price.

## Validation status
Proposal text reviewed against uploaded snapshot only. No schema, policy, flow or executable validation changes are included in this proposal. No conformance test has been run for the proposed behavior. Implementation must run `ruby tools/release/validate_release.rb releases/release2` and the external schema validator specified in CONTRIBUTING.md, including applicable Rego tests; record actual results and omissions.

## Checklist
- [x] Scope and proposed behavior documented
- [ ] Design and compatibility reviewed
- [ ] Normative artifacts implemented and aligned
- [ ] Positive/negative examples and conformance tests added
- [ ] Validation gate passed
- [ ] MAP-TITAN simulation aligned with accepted semantics
