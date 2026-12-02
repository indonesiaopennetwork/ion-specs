# Release 1 errata

Release 1 was published on 21 November 2026 and is immutable. The entries below
clarify example defects or omissions without changing the normative Release 1
schemas or API contracts. Corrected examples are maintained in the active
Release 2 draft.

## IONPayment e-wallet example

**Affected example:**
[`ewallet-payment.json`](../../releases/release1/schema/common/Payment/v1/examples/ewallet-payment.json)

The Release 1 example places the e-wallet-specific object in a top-level
`eWallet` property and uses `transactionId` for the payment gateway reference.
Those two property names do not match the published `IONPayment` schema. The
schema defines the instrument-specific object as `methodDetail` and the gateway
reference as `gatewayRef`.

This is an example-only problem. The published Release 1 `IONPayment` schema is
unchanged and already supports the corrected object, so Release 1 implementers
can use the same shape as the corrected
[Release 2 example](../../releases/release2/schema/common/Payment/v1/examples/ewallet-payment.json):

```json
{
  "@context": "https://schema.ion.id/release1/schema/common/Payment/v1/context.jsonld",
  "@type": "ion:IONPayment",
  "method": "EWALLET",
  "methodDetail": {
    "provider": "GOPAY",
    "accountRef": "+62812xxxxxxxx"
  },
  "status": "PAID",
  "gatewayRef": "TXN-2026-00001234",
  "paidAt": "2026-05-15T10:00:00Z"
}
```

## Catalog publication directives

**Affected example:**
[`publish_catalog.json`](../../releases/release1/flows/trade/patterns/storefront/v1/examples/publish_catalog.json)

The Release 1 Storefront `catalog/publish` example contains `message.catalogs`
but does not show the optional `message.publishDirectives` array. The Release 1
API contract already supports publish directives; the omission is limited to the
flow example and does not prevent Release 1 implementations from sending them.

When `publishDirectives` is omitted, the catalog type is inferred from its
contents, the update mode defaults to `MERGE`, and the catalog is visible to all
eligible subscribers. Implementers that need to state the catalog type, update
mode, resource inheritance, or restricted visibility should include a directive
whose `catalogId` matches the corresponding catalog. The
[Release 2 example](../../releases/release2/flows/trade/patterns/storefront/v1/examples/publish_catalog.json)
demonstrates the directive structure.
