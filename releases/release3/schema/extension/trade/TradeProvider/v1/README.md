# trade/provider/v1

Trade-sector provider attributes covering operational availability, operating
locations, hours, serviceability, invoicing, logistics, commerce channels, and
verification.

## Attaches to
`beckn:Provider.providerAttributes`

See `attributes.yaml` for complete field definitions.

## Participant extension

`participantExtension` is one optional opaque key-value object for Network
Participant-defined provider data. Keys are strings, values may be any JSON
value, and the ION schema does not constrain or interpret the entries.

## Implementation guidance

The following fields are implementation guidance rather than normative Release 3
requirements:

- `operationalStatus.status`
- `businessRegistration.nib`

This is not a normative Release 3 requirement. Per-step requirements must come
from Trade flow material included in the release.

## ION-specific refinements

- `providerLocations[]` supplies stable identifiers for provider operating
  locations while retaining the Beckn `Location` geo and address shape. These
  identifiers are the reference targets for performance
  `fulfillingLocationId` values and location-scoped provider rules.
- `serviceabilityByCategory[]` accepts the existing `geo` representation, the
  common `AdministrativeArea/v1` representation, or both. Existing geo-only
  payloads remain valid. An omitted `locationId` makes the rule provider-wide;
  the fulfilling location is selected during contracting. When both area forms
  are present, the destination must match both.
- `providerCategories[]` and `serviceabilityByCategory[].categoryId` use the
  same open `TRC-*` identifier space as `TradeResource.crc`. The suggested
  values are informative because Release 3 does not yet publish a normative CRC
  registry. Legacy provider-category slugs remain schema-valid strings but are
  noncanonical for new Release 3 catalogues.
- `businessRegistration` composes `IONBusinessRegistration`; the actual `nib`
  replaces the former registration boolean.
- `trustMarks[]` contains signed or verifiable Beckn Documents instead of a
  self-declared trusted-seller flag.
- `verification.level` adds the ION verification tier to the generic
  verification summary.
- `categoryLicenses[]` records category scope, licence identifiers, validity,
  issuer, and typed documentary evidence.

## Examples

- [`examples/dark-store-provider.json`](examples/dark-store-provider.json) — a
  provider with a dark-store fulfilment location and category availability.
- [`examples/cloud-kitchen-provider.json`](examples/cloud-kitchen-provider.json)
  — a prepared-food provider operating a cloud-kitchen location.

## Per-step required fields

The Release 3 [Storefront pattern](../../../../../flows/trade/patterns/storefront/v1/pattern.yaml)
lists the required fields at each included API step.

## Used in

[Release 3 Trade flow](../../../../../flows/trade/README.md) — Storefront catalog
publish step.

## Common rejection reasons

See the shared [Trade error registry](../../../../../../../errors/README.md) for the
error codes included in this release.

## Changelog

| Version | Date | Summary |
|---|---|---|
| v1 | 2026-06-02 | Initial release |
