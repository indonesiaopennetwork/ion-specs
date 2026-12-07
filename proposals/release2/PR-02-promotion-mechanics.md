# Release 2: Structured seller-led promotion mechanics

**Status:** Proposal for review; not normative or implemented.
**Baseline:** `main` snapshot `17df56c2bf9707f99751ff1ed24f35fe66185e0a` (Release 2 draft).

## Summary
Introduce a typed, optional mechanics structure within the ION Trade Offer extension, reusing existing fields rather than duplicating them. Define qualifying resource/offer identifiers and quantities, reward identifiers and quantities, reward form (percentage, fixed amount, free item or delivery), eligible scope, repetition limit, stacking precedence, validity and funding. Candidate wire names and JSON-LD IRIs require review before implementation. The BAP computes/proposes the benefit; the BPP validates against authoritative eligibility, stock and price, and returns the confirmed allocation. Define deterministic rounding, cap and non-overlapping price schedule rules. Specify how an applied benefit is allocated to commitments and recalculated on quantity reduction or cancellation; avoid retroactive repricing without preview and acceptance. Distinguish unconditional markdowns (PR-01).

## Current specification and gap
`TradeOffer/v1/attributes.yaml` has `offerType` values including `BUY_X_GET_Y`, `BUNDLE`, `VOUCHER`, `FREE_DELIVERY`, plus `minBasketAmount`, `maxDiscountAmount`, `voucherCode`, `usageLimitPerUser`, `customerSegment`, `subsidyBreakup` and `priceChangeSchedule`. These do not fully specify qualification and rewards for arbitrary Buy X Get Y or bundle offers.

## Changes
- `schema/extension/trade/TradeOffer/v1`, `TradeCommitment/v1`, `TradeConsideration/v1`
- `flows/trade/patterns/storefront/v1`, cancellation variant, future quantity update variant
- Trade rules/tests and examples.

Paths beginning `schema/` or `flows/` refer to `releases/release2/`. For any accepted schema change, align authoritative attributes, generated schema, context, vocabulary, profile, examples, renderer metadata and README. Update errors and generated registries/checksums where needed.

## Compatibility and dependencies
Additive optional extension. Existing offerType semantics and fields stay stable. Depends on PR-01 for price conventions and coordinates with PR-04 for cancellation.

## Acceptance criteria and testing
- B1G1, B2G1, distinct reward SKU, bundle, minimum spend, capped discount, conditional free delivery.
- Ineligible, expired, insufficient-stock and invalid reward examples; seller rejects or corrects buyer proposal.
- Stacking, funding allocation and integer IDR rounding verified.
- Partial cancellation/quantity reduction produces explainable revised totals and refund; payment and settlement allocations agree.

## Validation status
Proposal text reviewed against uploaded snapshot only. No schema, policy, flow or executable validation changes are included in this proposal. No conformance test has been run for the proposed behavior. Implementation must run `ruby tools/release/validate_release.rb releases/release2` and the external schema validator specified in CONTRIBUTING.md, including applicable Rego tests; record actual results and omissions.

## Checklist
- [x] Scope and proposed behavior documented
- [ ] Design and compatibility reviewed
- [ ] Normative artifacts implemented and aligned
- [ ] Positive/negative examples and conformance tests added
- [ ] Validation gate passed
- [ ] MAP-TITAN simulation aligned with accepted semantics
