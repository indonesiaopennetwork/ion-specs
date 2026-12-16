# Trade Resource Extension — Overview

Complete physical product attributes for all Trade sector categories. The most complex pack in ION — covers every product type from nasi goreng to smartphones to fresh mangoes.

## Catalogue serviceability signal (never stock count)

BPP manages actual inventory internally. Catalogue publication and discovery
transmit an indicative serviceability signal only: `IN_STOCK`, `LOW_STOCK`,
`OUT_OF_STOCK`, `PREORDER`, or `DISCONTINUED`. The discovery callback's
`context.timestamp` timestamps that returned view; there is no separate
availability-freshness property. The BPP checks current availability while
producing `/on_select` and checks again while producing `/on_init`. BAPs must not
request or display actual stock numbers or treat discovery as an inventory hold.

## Resource types
Four structural types control how the product is presented and ordered:
- `PLAIN`: single SKU — just buy it
- `VARIANT`: one of a family (size M/L/XL pizza is a VARIANT of the base pizza)
- `WITH_EXTRAS`: base + optional add-ons (garlic bread + optional extra cheese)
- `COMPOSED`: base + mandatory/optional customisation groups (build-your-own pizza)

## Category sub-objects
Each product category uses a specific sub-object: `food`, `preparation`, `packaged`, `regulatory`, `fashion`, `electronics`, `beauty`, `agritech`, `pharmacy`, `installation`, `warranty`. These are conditional — only include the sub-object relevant to the product category.

## Regulatory declarations
Food: nutritionalInfo, allergens, BPOM registration. Electronics: energy rating, warranty minimum P1Y. Fashion: fabric composition per SNI 0055. All products: countryOfOrigin ISO alpha-3.
