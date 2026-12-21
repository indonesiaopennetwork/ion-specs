# ION Release 3 release notes

Release 3 is the successor to Release 1. These notes classify compatibility
impact by change type. Release 3 was published into the `next` channel on 21
December 2026 and is immutable.

## Breaking changes

1. `IONPayment.refund` is now required when payment status is either `REFUNDED`
   or `PARTIALLY_REFUNDED`. Release 1 required it only for `REFUNDED`; the older
   behavior was an error.
2. `IONTradeProvider.serviceabilityByCategory`, when present, must not be empty.
   Producers with no category serviceability data must omit the property.
3. `/reconcile` and `/on_reconcile` use substantially revised payloads. The
   Release 1 reconciliation payload does not validate against Release 3.
4. An `IONTradeResource` whose `resourceStructure` is `VARIANT` must provide its
   variant details. Release 1 did not provide complete variant support.

Implementers moving from Release 1 must review these contracts and update
payload generation before selecting Release 3.

## Additive changes

1. Added Online Food Delivery and Quick Commerce profiles, including
   preparation, handover, delivery failure, cancellation, and no-return-for-food
   scenarios.
2. Added complete product variant support. Sellers can publish variant families,
   selection options, and a default sellable SKU.
3. Added richer pricing and promotion support, including list and selling prices,
   discounts, coupons, bundles, cashback, free delivery, packaging fees, and
   Indonesian tax details.
4. Expanded payment and reconciliation support with payment amounts, refunds,
   payout allocations, settlement summaries, and settlement-level dispute
   handling.
5. Added cost-plus commerce, allowing buyer applications to disclose and collect
   their customer charges separately from the seller's network price.
6. Added fulfilment choices and lifecycle details including self-pickup, delivery
   speed, split fulfilment, substitutions, returns, exchanges, delivery
   instructions, and handover attempts.
7. Added richer discovery and serviceability data, including administrative
   areas, external product taxonomies, search hints, seller badges, and provider
   location roles.
8. Added marketplace examples for in-house brands and independently listed
   sellers, with clearer commercial and settlement responsibilities.
9. Added Release 3 executable Rego rules, tests, and a signed bundle for
   validating payments, variants, prices, promotions, categorisation, discovery
   data, and tags.
10. Added a Postman collection generator and expanded end-to-end examples for
    catalog publication, discovery, ordering, cancellation, reconciliation, and
    support.
11. Added common Beckn errors to the unified shared error catalogue.

## Corrective changes

1. Corrected Trade transaction messages to use `IONPayment` in settlement
   attributes. `IONSettlementReconciliation` is reserved for `/reconcile` and
   `/on_reconcile`.
2. Added missing catalog-publication directives and corrected catalog visibility
   handling in examples and generated Postman collections.
3. Corrected price, discount, and tax calculations and made the related examples
   complete, valid payloads.
4. Corrected commitment allocation quantities to use the standard `Quantity`
   shape.
5. Fixed schema and example regressions, including invalid YAML, deep-schema
   validation failures, and an incorrect Home and Garden category code.
6. Updated the Postman generator to remove deprecated context fields, set
   required collection variables, and create a transaction ID when one is absent.
7. Removed the unsupported `BLAKE2b-512` reference and repaired paths and
   validators after flows, examples, and errors moved to shared locations.

## Documentation and repository organization

1. Moved shared flows and complete action-message examples to their canonical
   root flow tree. They evolve under shared-flow governance rather than the
   integer-release lifecycle; the annotated Release 3 tag will preserve their
   publication-time state.
2. Moved errors to the canonical shared error registry. Error definitions follow
   their independent additive lifecycle and are not copied into the Release 3
   directory.
3. Added Release 3 rule-authoring and ONIX direct-bundle integration guidance.

Documentation-only and repository-organization changes do not independently
alter the Release 3 wire contract. Where an item also changes schema or runtime
behavior, it is classified above as breaking, additive, or corrective.
