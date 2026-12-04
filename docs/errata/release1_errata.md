# Release 1 errata

The entries below list errors in Release 1 identified so far.

## IONPayment usage
- During the transaction (`init` through `on_cancel` and `on_update`), the
  Release 1 Trade examples use `IONSettlementReconciliation` as
  `Settlement.settlementAttributes` instead of `IONPayment`. The descriptions
  of `IONSettlementReconciliation` in the Release 1
  `common/Settlement/v1` schema (`attributes.yaml`, `schema.json`) and in
  `core/api/v2.0.0/ion-additional.yaml` describe the same use, so the error is
  in those descriptions as well as the examples; the schema constraints are
  unaffected. `IONSettlementReconciliation` belongs only in `/reconcile` and
  `/on_reconcile`. This has been [fixed in Release 2](https://github.com/indonesiaopennetwork/ion-specs/pull/62).

## Catalog publication directives
- The Release 1 Storefront `catalog/publish` example was missing the
  `publishDirectives` key. It has been [added in Release 2](https://github.com/indonesiaopennetwork/ion-specs/pull/62).
