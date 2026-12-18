# ION errors

Errors are governed independently of integer specification releases, like the
shared root [policy registry](../policies/registry.json). New releases normally
add errors to this registry without removing or materially redefining existing
codes. Implementers can therefore retain stable handling for an error code
across release upgrades.

The initial root registry was promoted from the Release 2 draft. It contains 19
Trade errors and 30 individually reviewed Logistics errors. Their
release-qualified `schema_ref` values preserve the Release 2 schema artifacts
against which those definitions were validated, while `flow_ref` values resolve
to the canonical shared root flows.

[`beckn.yaml`](beckn.yaml) is the discoverability catalogue for the 76 canonical
Beckn Protocol v2 codes in the active draft's `ErrorCode` enum. The generator
requires its codes and ordering to match that enum exactly. The release-qualified
OpenAPI contract remains the normative wire schema. Each catalogue entry has an
informative English title and description to aid discovery; this prose does not
redefine the canonical code or protocol behavior.

[`trade.yaml`](trade.yaml) and [`logistics.yaml`](logistics.yaml) are the
authoritative ION sector sources. [`registry.json`](registry.json) is their
combined, deterministic shared index. It keeps Beckn codes in the separate
`protocolErrors` collection and ION sector codes in `errors`, so consumers do
not have to infer their scope from naming conventions.

### Beckn protocol codes and ION causes

The top-level Beckn `Error.code` identifies the canonical protocol error and
uses a code from the `ErrorCode` enum, such as
`BIZ_QUANTITY_UNAVAILABLE`. When a more specific ION or downstream reason is
available, `Error.details.cause.code` may carry that underlying code, such as
`ION-A3010` or `ION-B6003`.

The optional `protocol_code` field on an ION sector entry records this
relationship in the other direction. Registry generation rejects a
`protocol_code` that is not present in the Beckn catalogue.

Published codes must not be reused or removed. When continued use should be
discouraged, retain the original entry and add `deprecated: true`, a
`deprecatedAt` ISO 8601 date, and, when a replacement exists, `supersededBy`
with the replacement error code. Deprecation must not silently change the
meaning of the original code.

When a Trade error is returned through a Beckn `AsyncError`, its
`protocol_code` is the canonical top-level `error.code`. The corresponding
`ION-Axxxx` identifier may be carried as `error.details.cause.code` to preserve
the sector-specific reason while keeping the wire-level code conformant to the
closed Beckn error-code enum.

Seven other working Trade errors were deliberately omitted because they refer to
the excluded `live-commerce`, `digital-goods`, or `returns` flows. They can be
reviewed with those flows for a future integer release.

The Release 2 Logistics migration reviewed all 97 legacy codes. Sixty-seven were deferred
because they depend on unavailable branches or rules, duplicate cross-sector
errors, or describe informational state rather than an error. The exact
disposition is recorded in
[`../tools/release/release1-logistics-error-map.yaml`](../tools/release/release1-logistics-error-map.yaml)
and the [internal migration ledger](../docs/temp/ION_Release1_Logistics_Error_Migration_Ledger.md).

Regenerate and check the registry with:

```bash
ruby tools/release/generate_error_registry.rb --write
ruby tools/release/generate_error_registry.rb
ruby tools/release/validate_logistics_errors.rb releases/release2
```
