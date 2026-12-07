# Release 2: Partial quantity reduction through Update

**Status:** Proposal for review; not normative or implemented.
**Baseline:** `main` snapshot `17df56c2bf9707f99751ff1ed24f35fe66185e0a` (Release 2 draft).

## Summary
Define quantity-reduction update scenario using existing UpdateAction/OnUpdateAction and preview/commit semantics. Use stable contract and commitment IDs; BAP proposes a positive reduced quantity; BPP checks eligible unfulfilled quantity, cutoff, fees and policies. Full commitment removal remains cancel; reject zero quantity on this branch. Preview returns revised quantities, consideration, affected Performances and proposed refund without mutation; commit verifies current contract version/preview terms and is idempotent. Preserve original consideration and payment records as in cancellation variant; define audit representation for original versus remaining quantity. Recalculate promotions, delivery charges, taxes, refunds and settlement allocations, without increasing payable amount silently. Seller-initiated changes must follow the existing unsolicited callback conventions and explicit financial acceptance rules where applicable.

## Current specification and gap
Cancellation variant README explicitly excludes cancelling some units of a commitment and defers it to a Trade update variant. Storefront already has update_preview, on_update_preview, update and on_update examples for delivery instruction changes, with context.try true/false. This is a flow completion request, not a proposal to move quantity reduction into cancel or support.

## Changes
- `flows/trade/patterns/storefront/v1/examples/{update_preview,on_update_preview,update,on_update}.json` (reference existing pattern)
- `flows/trade/variants/cancellation/v1/README.md`; new quantity-update variant and examples
- `schema/extension/trade/TradeCommitment/v1`, `TradeConsideration/v1`, `TradeContract/v1`, `TradePerformance/v1`; Trade rules/tests.

Paths beginning `schema/` or `flows/` refer to `releases/release2/`. For any accepted schema change, align authoritative attributes, generated schema, context, vocabulary, profile, examples, renderer metadata and README. Update errors and generated registries/checksums where needed.

## Compatibility and dependencies
Additive flow. Do not redefine cancel/support. Depends on PR-02, PR-03 and PR-05 for combined cases; plain quantity reduction can be reviewed separately.

## Acceptance criteria and testing
- 3 × IDR 300,000 reduced to 2: with no fees/tax adjustments/conditional promotions, refund IDR 300,000; active merchandise total IDR 600,000.
- Preview does not change persisted state; repeated commit cannot refund twice.
- Reject zero, increased, already delivered, stale or policy-ineligible quantities.
- Complete cancellation still uses cancel. Refund and settlement figures reconcile; combined promotion and split-shipment scenarios covered.

## Validation status
Proposal text reviewed against uploaded snapshot only. No schema, policy, flow or executable validation changes are included in this proposal. No conformance test has been run for the proposed behavior. Implementation must run `ruby tools/release/validate_release.rb releases/release2` and the external schema validator specified in CONTRIBUTING.md, including applicable Rego tests; record actual results and omissions.

## Checklist
- [x] Scope and proposed behavior documented
- [ ] Design and compatibility reviewed
- [ ] Normative artifacts implemented and aligned
- [ ] Positive/negative examples and conformance tests added
- [ ] Validation gate passed
- [ ] MAP-TITAN simulation aligned with accepted semantics
