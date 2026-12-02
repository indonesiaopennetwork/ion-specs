# Release 1 errata

The entries below list errors in release1 identified so far.

## IONPayment usage
- During transaction, the extension object for settlementAttributes used was IONSettlementAttributes instead of IONPayment in th examples. This error does not affect schema, but just examples. This has been [fixed. in release2 ](https://github.com/indonesiaopennetwork/ion-specs/pull/62)


## Catalog publication directives
- The Release 1 Storefront `catalog/publish` example was missing the publishDirectives key. It has been [added in release2](https://github.com/indonesiaopennetwork/ion-specs/pull/62) 
