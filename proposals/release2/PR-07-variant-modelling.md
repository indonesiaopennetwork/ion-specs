# Release 2: Multi-dimensional product variant modelling

**Status:** Draft design proposal; neither option is normative or implemented by this PR.
**Baseline:** Uploaded `main` snapshot `17df56c2bf9707f99751ff1ed24f35fe66185e0a` (Release 2 draft), and MAP-TITAN_3.html. Recheck against current main and any open catalogue PR before implementation.

## Objective and current gap
A product family may have multiple variant dimensions (e.g. colour and size, or colour and storage). Buyer Apps need an unambiguous declaration of those dimensions and the values for each actual SKU, without treating every possible combination as available.

MAP-TITAN's `variantFields()` emits a single `variantGroup.variantOn` from the first configured axis but emits `variantValues` for all axes. This produces inconsistent examples. `releases/release2/schema/extension/trade/TradeResource/v1/attributes.yaml` describes variant-related fields as inherited from RetailResource 2.1, but the pinned `schema/vendored/beckn/schemas/RetailResource/2.1/attributes.yaml` does not define them in the reviewed snapshot. Resolve the effective inheritance and `variantMatrix` semantics before choosing a wire representation. Do not change pinned upstream artifacts merely to fill an ION extension gap.

## Option A — multiple groups, one per dimension (colleague's proposal)
Illustrative resourceAttributes fragment, not validated wire format:

```json
{
  "parentResourceId": "RES-TSHIRT",
  "variantGroups": [
    {"id": "VG-TSHIRT-COLOUR", "variantOn": "colour"},
    {"id": "VG-TSHIRT-SIZE", "variantOn": "size"}
  ],
  "variantValues": [
    {"option": "colour", "value": "Black"},
    {"option": "size", "value": "M"}
  ]
}
```

Preserve the scalar meaning of `variantOn` per group, but introduce a plural container. Define stable family-scoped group IDs and whether groups are repeated per SKU or referenced from a parent. Assess compatibility with readers expecting singular `variantGroup`.

## Option B — one group per family, multiple dimensions (recommended for review)
Illustrative resourceAttributes fragment, not validated wire format:

```json
{
  "parentResourceId": "RES-TSHIRT",
  "variantGroup": {
    "id": "VG-TSHIRT",
    "name": {"id": "Kaos", "en": "T-shirt"},
    "variantOn": ["colour", "size"]
  },
  "variantValues": [
    {"option": "colour", "value": "Black"},
    {"option": "size", "value": "M"}
  ]
}
```

Keep one group identity for the product family and declare all axes in it. This is conceptually simpler if the group represents related SKUs, but changing `variantOn` from scalar to array may break existing consumers. Evaluate an additive dimensions field or a versioned migration rather than silently changing the field type. If the upstream group is actually dimension-scoped, Option A may be more appropriate. Confirm before adopting either option.

## Shared requirements
- Define family, SKU, group and dimension identities and their uniqueness scope; clarify whether parent is published or only referenced.
- Each variant value must refer to a declared dimension; each required dimension must have exactly one value per SKU. Define optional dimensions explicitly, if supported.
- Use stable machine identifiers and separate localised labels; decide canonical identifiers and mapping for color/colour and other aliases.
- Reject duplicate dimensions and duplicate SKU combinations in a family. Define canonical comparisons and value types; do not rely on display labels for identity.
- Define default variant semantics (one default per family where required) and availability behavior if the default becomes unavailable.
- Only publish valid combinations, with SKU-specific inventory, Offer, price and images as applicable. Do not generate the Cartesian product as purchasable inventory.
- Define `variantMatrix` role, ownership and consistency with actual SKU records; avoid duplicate sources of truth.

## Affected artifacts and compatibility
Review Release 2 TradeResource attributes, generated schema, JSON-LD context, vocabulary, storefront catalogue examples, entity/variant documentation and semantic validation rules. Check related open catalogue changes and use the smallest compatible extension. Preserve Release 1 and pinned vendored schemas. Specify legacy single-dimension behavior and migration before introducing a new container or changing a field type. No dependency on the six marketplace proposals is assumed; coordinate overlapping classification and pricing examples.

## Acceptance criteria
- Single-axis and multi-axis products render correct Buyer App selectors; include two-axis T-shirt and three-axis electronics examples.
- Each published SKU resolves to exactly its declared values and associated Offer; unavailable combinations are not selectable.
- Negative examples cover undeclared option, missing required axis, duplicate axis/value, duplicate SKU combination, inconsistent group definitions and multiple defaults.
- Test family identity, stable IDs, sparse combinations, SKU-specific pricing/stock, and single-axis backward compatibility.
- MAP-TITAN_4.html uses the accepted model in its product editor, buyer preview, catalogue generator, validation, dictionary and change register.

## Review decision requested
Choose Option A, Option B or an upstream-compatible alternative; agree the migration strategy and role of variantMatrix. Update examples only after the model is agreed.

## Validation status
This PR adds a design proposal only. No schema or application changes and no conformance tests are included. After implementation, run `ruby tools/release/validate_release.rb releases/release2` and applicable schema and semantic validation suites; record results and skipped checks.
