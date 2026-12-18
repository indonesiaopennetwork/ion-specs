## Introduction
This document is the release notes for release2 of ION specifications.

## Breaking changes

1. In release1, in the IONPayment object, only status "REFUNDED" needed the refund object. Now both "REFUNDED" and "PARTIALLY_REFUNDED" need refund object. This was an error in release1.

2. In release1, in the IONTradeProvider, the serviceabilityByCategory could be empty. Now it is not allowed. If the data is not there, skip the key instead of keeping an empty value. 

3. `/reconcile` and `/on_reconcile` have undergone significant changes. Their implementation in release1 was primitive and that primitive payload does not validate now. 

4. In IONTradeResource, if the `resourceStructure` is `VARIANT`, Variant details is required. release1 did not have full Variant support.


## New Features

1. Added Online Food Delivery and Quick Commerce profiles, including preparation, handover, delivery failure, cancellation and no-return-for-food scenarios.

2. Added complete product variant support. Sellers can publish variant families, selection options and a default sellable SKU.

3. Added richer pricing and promotion support, including list and selling prices, discounts, coupons, bundles, cashback, free delivery, packaging fees and Indonesian tax details.

4. Expanded payment and reconciliation support with payment amounts, refunds, payout allocations, settlement summaries and settlement-level dispute handling.

5. Added cost-plus commerce, allowing buyer apps to disclose and collect their own customer charges separately from the seller's network price.

6. Added fulfilment choices and lifecycle details such as self-pickup, delivery speed, split fulfilment, substitutions, returns, exchanges, delivery instructions and handover attempts.

7. Added richer discovery and serviceability data, including administrative areas, external product taxonomies, search hints, seller badges and provider location roles.

8. Added marketplace examples for in-house brands and independently listed sellers, with clearer commercial and settlement responsibilities.

9. Added Release 2 executable Rego rules, tests and a signed bundle for validating payments, variants, prices, promotions, categorisation, discovery data and tags.

10. Added a Postman collection generator and expanded end-to-end examples for catalog publication, discovery, ordering, cancellation, reconciliation and support.

11. Moved flows, full-message examples and errors into shared canonical registries, and added common Beckn errors to the unified error catalogue.

## Bug Fixes

1. Corrected Trade transaction messages to use `IONPayment` in settlement attributes. `IONSettlementReconciliation` is now reserved for `/reconcile` and `/on_reconcile`.

2. Added the missing catalog publication directives and corrected catalog visibility handling in examples and generated Postman collections.

3. Corrected price, discount and tax calculations and made the related examples complete, valid payloads.

4. Corrected commitment allocation quantities to use the standard `Quantity` shape.

5. Fixed schema and example regressions, including invalid YAML, deep-schema validation failures and an incorrect Home and Garden category code.

6. Updated the Postman generator to remove deprecated context fields, set required collection variables and create a transaction ID when one is absent.

7. Removed the unsupported `BLAKE2b-512` reference and repaired paths and validators after flows, examples and errors moved to their shared locations.
