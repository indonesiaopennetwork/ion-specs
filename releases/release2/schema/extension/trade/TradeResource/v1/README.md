# trade/resource/v1

Physical product attributes for all Trade sector categories.

> **Sector boundary:** This pack covers physical products, including prepared food for the OFD profile.
> Restaurant meals and prepared-to-order food delivery belong to the Trade Online Food Delivery profile,
> which is included as a draft reference profile in Release 2.

## Attaches to
`beckn:Resource.resourceAttributes`

## Catalogue serviceability and transaction-time availability

**Stock count is NEVER transmitted over the network.** Catalogue publication
and discovery carry indicative serviceability signals only:
- `IN_STOCK` — adequate quantity
- `LOW_STOCK` — limited, BAP may show urgency
- `OUT_OF_STOCK` — not available
- `PREORDER` — available for pre-order
- `DISCONTINUED` — permanently removed

It is `availability.status`, required whenever `availability` is present,
with the optional `maxOrderQty`, `backorderAllowed` and `substitutionAllowed`.
`availability` accepts no other fields, so a stock count cannot be published.

These catalogue fields are not a fresh inventory assertion and therefore do not
carry a separate `asOf` property. For a discovery result, the callback's
`context.timestamp` is the timestamp of the returned catalogue view. Before
pricing or accepting the transaction, the BPP revalidates current availability
and communicates the result in `/on_select`, then revalidates it again when
finalizing the order in `/on_init`. Consumers must not treat an earlier catalogue
or discovery status as a reservation or guarantee of supply.

## Resource types

Every catalogue Resource carries its buyer-facing `name` and, where required,
`shortDesc` in the Beckn `Resource.descriptor`. Both remain the upstream string
fields. `resourceAttributes` does not duplicate or narrow them.

| Type | Use | Required fields |
|---|---|---|
| PLAIN | Single SKU, no choices | availability, images |
| VARIANT | One concrete SKU in a selectable family | `variantFamilyId`, `variantGroups`, `variantValues`, `isDefaultVariant` |
| WITH_EXTRAS | Base SKU with optional add-ons | `offerAttributes.customization.groups[]` |
| COMPOSED | Base SKU with mandatory or optional groups | `offerAttributes.customization.groups[]` |
| BUNDLE | Several component resources sold together | Offer and catalogue rules identify the components |

### Variant families

Publish every available size, colour, storage, or other combination as its own
Resource and Offer. Siblings share `variantFamilyId` and identical ordered
`variantGroups`. Each `variantValues` entry references one group with `option`,
provides a stable language-independent `code`, and presents its label as
`LocalisedText` in `value`. Entries occur once per group and in group order.
Exactly one sibling is the default. An option-code combination with no Resource
is unavailable.

Use Offer `customization.groups[]` only for add-ons. A variant SKU with add-ons
remains `resourceStructure: VARIANT`.

### External categorisation

`categorisation[]` optionally maps a Resource to one or more external product
taxonomies. Every entry carries a shared-policy `taxonomyRef`, the category
`code` exactly as its owner publishes it, and `primary`. An entry may also carry
the owner's human-readable `path`. The path is descriptive and deliberately has
no hierarchy syntax constraint; `code` remains authoritative. Exactly one entry
is primary when the array is present. External categorisation supports catalogue
mapping and discovery; it does not replace the optional ION `crc` field.

Approved taxonomy identifiers and their pinned source versions are governed in
the repository-level [shared policy registry](../../../../../../../policies/README.md).
An unregistered or non-approved `taxonomyRef` is rejected by the Release 2
executable rules using policy-derived runtime data.

## Participant extension

`participantExtension` is one optional opaque key-value object for Network
Participant-defined resource data. Keys are strings, values may be any JSON
value, and the ION schema does not constrain or interpret the entries.

## Discovery hints

`discoveryHints` optionally carries localized search keywords, suggested filters,
and related-product references. These are advisory inputs to discovery; they do
not guarantee ranking or placement. Filter `path` values are RFC 6901 JSON
Pointers relative to `resourceAttributes`, and the declared values describe the
current SKU rather than its whole variant family.

Each related-product entry names exactly one `resourceId` or `variantFamilyId`.
The target must belong to the same provider and may appear either in the same
payload or in that provider's current catalogue. Publishers must not reference
the current Resource or its own variant family. Resolution against an existing
catalogue and keyword relevance are catalogue-service checks; schema validation
cannot establish them.

`discoveryHints.tags[]` carries registered, time-bounded seller claims. Each
entry has a `tagRef`, `validFrom`, and `validUntil`; the registered TAG policy
defines its display text, meaning, and maximum validity. An expired tag remains
historical data but is not displayed. These claims are not ION verification:
halal, BPOM registration, authenticity, and official-store status come only
from their verified fields. The draft `best-seller` policy compares products
within the same Resource `crc`; external categorisation is not used for this
Release 2 rule.
Because that comparison population would otherwise be undefined, a Resource
using the `best-seller` tag must supply `crc`, even though `crc` remains optional
for Resources that do not use a `SAME_CRC` tag.

## Category-specific sub-objects
| Sub-object | Applicable to |
|---|---|
| food | Food & Beverage, Grocery |
| preparation | F&B, perishables |
| packaged | FMCG, grocery, pharma, cosmetics |
| regulatory | All regulated products |
| fashion | Apparel, accessories |
| electronics | Electronics, appliances |
| beauty | Cosmetics, personal care |
| agritech | Fresh produce, agricultural |
| pharmacy | Medicines, OTC |
| installation | Appliances, furniture |
| warranty | Electronics, durables |

### Fashion and electronics attributes

`fashion` and `electronics` carry the attributes Indonesian sellers state for
every product, so buyer apps can filter and compare on them:

| Sub-object | Fields |
|---|---|
| fashion | `gender`, `size`, `sizeChart`, `fabric`, `fabricComposition`, `garmentType`, `textileType` (batik, tenun, songket, ikat, lurik, karawo, ...), `productionTechnique` (batik tulis / cap / kombinasi / printing, tenun ATBM / gedog, ...), `motif`, `dyeType`, `handmade`, `lining`, `fit`, `sleeveLength`, `neckline`, `occasion[]`, `measurements` (chest, waist, hip, length, shoulder, sleeve — cm), `careInstructions[]` |
| electronics | `osType`, `connectivity[]`, `wattage`, `voltage`, `energyRating`, `deviceType`, `modelNumber`, `processor`, `ram`, `storage`, `screenSizeInch`, `displayType`, `batteryCapacity`, `powerSource`, `plugType`, `ipRating`, `warrantyType`, `sdppiCertificate`, `tkdnPercentage`, `inTheBox[]` |

The region a motif or weave comes from is `regionOfOrigin`; colour is
`physical.appearance.color`; warranty duration and terms are `warranty`. See
[`examples/fashion-kemeja-batik.json`](examples/fashion-kemeja-batik.json) and
[`examples/electronics-smartphone.json`](examples/electronics-smartphone.json).

### Seller-defined attributes

`additionalAttributes[]` holds attributes the pack has no field for, as
`name` / `value` pairs with an optional `unit` (up to 30). Buyer apps show
them on the product page; they are not used for filtering. A value the pack
defines a field for belongs in that field.

## Regulatory
PerBPOM 31/2018 (packaged goods), UU 8/1999 (consumer protection), 
PerBPOM 23/2019 (cosmetics), PP 36/2023 (electronics warranty),
Permenkominfo 16/2018 (SDPPI device certification), Permenperin 29/2017 (TKDN)

## Implementation guidance

The schema defines product structure and its within-object conditions. Per-step
requirements remain in the Trade flow material. Every included Trade catalogue
pattern requires `resourceStructure` and `resourceTangibility`; variant family
consistency across multiple Resources is enforced by the Release 2 executable
rules.

## Category-specific required fields

Which fields within this pack are mandatory depends on the CRC (Catalogue Resource Category) you assign to your resource. For example:

- `TRC-fashion` — `fashion.gender`, `fashion.size`, `fashion.fabric`, `fashion.fabricComposition` become required
- `TRC-food-bev` — `food.*` block and `packaged.*` block become required
- `TRC-electronics` — `electronics.connectivity[]` and `warranty` become required

These category examples are informative only. Release 2 does not publish an
`x-ion-crc-rules` registry.

Additional focused object examples:

- [`examples/electronics-variant.json`](examples/electronics-variant.json) — an
  electronics SKU-family variant with discovery and location-availability data.
- [`examples/prepared-food-resource.json`](examples/prepared-food-resource.json)
  — a prepared-food resource with menu choices and preparation declarations.

## Required for catalogue indexing

> **Silent non-indexing warning.** minimalForDiscovery includes `resourceStructure`, `resourceTangibility`, `images`, `availability`, `ageRestricted`, `countryOfOrigin` — missing any of these causes the resource to be accepted but not indexed for discovery.

## Per-step required fields

The Release 2 [Storefront pattern](../../../../../flows/trade/patterns/storefront/v1/pattern.yaml)
lists the required fields at each included API step.

## Used in

[Release 2 Trade flow](../../../../../flows/trade/README.md) — used by Storefront v1.

## Common rejection reasons

Consult the included Trade error and flow material for Release 2 rejection rules.

## Changelog

| Version | Date | Summary |
|---|---|---|
| v1 | 2026-06-02 | Initial release |
| v1 | 2026-10-16 | Draft: structured `fashion` and `electronics` attributes for Indonesian products; `additionalAttributes[]` for seller-defined attributes; `availability` defined (status enum, never a stock count) |
| v1 | 2026-12-07 | Draft: restored product structure and tangibility, defined SKU-family variants with ordered `variantGroups` and localized `variantValues`, and restored conditional requirements. |
| v1 | 2026-12-08 | Draft: moved taxonomy registration to shared policy governance and restored the descriptive category `path`. |
| v1 | 2026-12-07 | Draft: added optional external `categorisation[]` with taxonomy references. |
| v1 | 2026-12-07 | Removed duplicate localized product `name` and `shortDesc`; catalogue flows use the canonical Beckn `Resource.descriptor` strings. |
