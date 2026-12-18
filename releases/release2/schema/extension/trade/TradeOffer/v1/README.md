# trade/offer/v1

Terms of sale — cancellation, returns, warranties, COD, promotions.

## Attaches to
`beckn:Offer.offerAttributes`

## Participant extension

`participantExtension` is one optional opaque key-value object for Network
Participant-defined offer data. Keys are strings, values may be any JSON value,
and the ION schema does not constrain or interpret the entries.

## Schema layers

`IONTradeOffer` inherits from upstream `RetailOffer/v2.1` and adds ION policy,
promotion, payment, language, logistics-pricing, customization, and participant
extension properties. The root of `schema.json` resolves to `IONTradeOffer`.

## Catalogue price semantics

For `catalog/publish` and `on_discover`, `offerAttributes.price` describes the
tax-inclusive selling price for one unit of what the Offer covers:

- `price.value` is the selling price.
- `price.components` contains exactly one `UNIT` component. Its value is the
  tax-inclusive list price.
- A reduced price contains exactly one additional `DISCOUNT` component with a
  negative value. Without a reduction, no `DISCOUNT` component is sent.
- Catalogue Offer prices use no other component types. Tax, delivery, fees and
  other order-level amounts belong in the applicable Consideration breakup.
- Every component uses the same currency as `price.currency`.
- The component values sum exactly to `price.value`.

For example, a list price of IDR 99,000 discounted by IDR 10,000 is:

```json
{
  "currency": "IDR",
  "value": 89000,
  "components": [
    {"type": "UNIT", "currency": "IDR", "value": 99000},
    {"type": "DISCOUNT", "currency": "IDR", "value": -10000}
  ]
}
```

A buyer application shows a struck-through list price only when the negative
`DISCOUNT` component is present. Rule `ION-R2-TRD-0004` enforces these catalogue
price invariants. Detailed tax breakup and tax calculation are separate work;
this rule does not choose a tax regime or tax rate.

## Promotion mechanics

`mechanics` groups the fields that define how a promotion works. Exactly one
group is present, and `offerType` selects it:

| `offerType` | Required group | Key fields |
|---|---|---|
| `DISCOUNT`, `FLASH_SALE` | `mechanics.discount` | `discount`, `appliesTo`; basket discounts also require `minBasketAmount` |
| `BUY_X_GET_Y` | `mechanics.buyXGetY` | buy/get quantities, reward scope, reward discount |
| `BUNDLE` | `mechanics.bundle` | two or more Resource IDs and their quantities |
| `CASHBACK` | `mechanics.cashback` | benefit, credit form and timing, funder |
| `VOUCHER` | `mechanics.voucher` | activation code and discount |
| `FREE_DELIVERY` | `mechanics.freeDelivery` | minimum basket and optional delivery-subsidy cap |

`LIST_PRICE` and `AUCTION` do not accept `mechanics`. The existing RetailOffer
fields remain authoritative: `price` is the selling price (including the total
bundle price), `validity` is the promotion period, and the outer Offer's
`resourceIds` identifies the Resources covered by the Offer. A BUNDLE's
`resourceIds` must exactly match the unique Resource IDs in
`mechanics.bundle.components`; rule `ION-R2-TRD-0008` enforces this cross-object
condition.

For an item-level discount, the discounted amount is already reflected in
`price`; a transaction processor must not apply `mechanics.discount` a second
time. Basket, voucher, and free-delivery mechanics are eligibility and
calculation inputs evaluated later against the transaction basket. The legacy
flat fields `minBasketAmount`, `maxDiscountAmount`, and `voucherCode` are
deprecated and cannot be combined with grouped `mechanics`.

Apply promotions in this order when more than one compatible Offer contributes
to a transaction: item discount, basket discount, voucher, delivery subsidy,
then tax calculation. Stacking remains governed by `stackingGroup` and
`stackingRules`.

When a bundle must be allocated across component Resources for tax or refund
purposes, allocate the inherited bundle `price.value` proportionally to the
components' undiscounted values, round to whole currency units using the
largest-remainder method, and calculate component tax on the allocated values.

## Customization groups

`customization.groups` publishes the choices available for an offer. Each group
declares its selection rule and its available options; an option may include a
fixed or percentage price delta and may refer to another Resource or Offer.
The buyer's chosen group and option codes are recorded later in
`IONTradeCommitment.selectedCustomizations`.

## Policy IRIs
ION uses IRI-encoded policy identifiers for canonical terms:

### Return policies
- `ion://policy/return.7d.sellerpays` — 7-day return, seller arranges pickup
- `ion://policy/return.15d.sellerpays` — 15-day return, seller pays
- `ion://policy/return.7d.buyerpays` — 7-day return, buyer ships back
- `ion://policy/return.standard.none` — no returns
- `ion://policy/return.prepared-food.none` — no routine physical return for prepared food; remedies use support

### Cancellation policies
- `ion://policy/cancel.prepacked.free` — free cancellation before packed
- `ion://policy/cancel.mto.nofee-before-prepare` — MTO free before preparation
- `ion://policy/cancel.standard.none` — no cancellation

### Warranty policies
- `ion://policy/warranty.1y.manufacturer`
- `ion://policy/warranty.2y.manufacturer`
- `ion://policy/warranty.standard.none`

### Dispute policies
- `ion://policy/dispute.consumer.bpsk` — B2C via BPSK
- `ion://policy/dispute.commercial.bani` — B2B via BANI arbitration

## Settlement policy

`policies.settlement` states the seller's payout terms for orders of the offer:

| Field | Meaning |
|---|---|
| `settlementBasis` | Event the payout clock starts from: `ON_CONFIRMATION`, `AFTER_SHIPMENT`, `AFTER_DELIVERY`, `AFTER_RETURN_WINDOW` |
| `settlementWindow` | ISO 8601 duration after that event within which the seller is paid, e.g. `P1D` |
| `policyRef` | Optional ION-registered settlement policy URI |

The shared policy registry currently defines these draft settlement terms:

| Policy IRI | Inline basis | Inline window |
|---|---|---|
| `ion://policy/settlement.after-delivery.1d` | `AFTER_DELIVERY` | `P1D` |
| `ion://policy/settlement.after-delivery.2d` | `AFTER_DELIVERY` | `P2D` |
| `ion://policy/settlement.after-delivery.7d` | `AFTER_DELIVERY` | `P7D` |
| `ion://policy/settlement.after-return-window.1d` | `AFTER_RETURN_WINDOW` | `P1D` |

These terms define when payment falls due, not how money moves. When a
`policyRef` is supplied, its registered basis and window are the values the
inline `settlementBasis` and `settlementWindow` must represent.

The payout falls due `settlementWindow` after the `settlementBasis` event. When
an order has several offers, the term giving the latest due date applies to the
whole contract. `SettlementBasis` and `SettlementWindow` are defined in
[`common/Settlement/v1`](../../../../common/Settlement/v1/README.md). The
buyer finder fee the seller pays the buyer app is on the offer's consideration
(`considerationAttributes.buyerFinderFee`,
[`TradeConsideration/v1`](../../TradeConsideration/v1/README.md)), not part of
this policy.

```json
"policies": {
  "settlement": { "settlementBasis": "AFTER_DELIVERY", "settlementWindow": "P1D" }
}
```

## Examples

- [`docs/examples/catalog-publish-price-tax-discount.json`](docs/examples/catalog-publish-price-tax-discount.json) — a focused anonymous `catalog/publish` message showing a complete Offer with tax-inclusive list and selling price components together with its pre-tax discount and PPN consideration breakup.
- [`examples/food-offer.json`](examples/food-offer.json) — an F&B offer with customization groups, policies, and settlement terms.
- [`examples/electronics-offer.json`](examples/electronics-offer.json) — an electronics offer with its policies and settlement terms.
- [`examples/promotion-discount.json`](examples/promotion-discount.json) — item discount already reflected in the inherited price.
- [`examples/promotion-flash-sale.json`](examples/promotion-flash-sale.json) — time-bound discount using inherited validity.
- [`examples/promotion-buy-x-get-y.json`](examples/promotion-buy-x-get-y.json) — buy-two-get-one reward selected from a Resource list.
- [`examples/promotion-bundle.json`](examples/promotion-bundle.json) — component quantities with the bundle total in inherited price.
- [`examples/promotion-cashback.json`](examples/promotion-cashback.json) — marketplace-funded wallet cashback.
- [`examples/promotion-voucher.json`](examples/promotion-voucher.json) — activation code and basket threshold.
- [`examples/promotion-free-delivery.json`](examples/promotion-free-delivery.json) — basket threshold and delivery-subsidy cap.
- [`examples/cost-plus-delivery-offer.json`](examples/cost-plus-delivery-offer.json) — COST_PLUS permission with seller-defined delivery choices.
- [`examples/food-delivery-offer.json`](examples/food-delivery-offer.json) — prepared-food customization, pickup, and delivery terms.

## Implementation guidance

The following fields are implementation guidance rather than normative Release 2
requirements:

- `policies.cancellation.policyRef`
- `policies.returns.policyRef`
- `policies.warranty.policyRef`
- `policies.dispute.policyRef`
- `policies.grievanceSla.policyRef`
- `policies.paymentTerms.policyRef`
- `policies.cancellation.allowed` (inherited from RetailOffer)
- `policies.returns.allowed` (inherited from RetailOffer)
- `contactDetailsConsumerCare`
- `paymentConstraints.codAvailable` (inherited from RetailOffer)
- `timeToShip`

This is not a normative Release 2 requirement. Per-step requirements must come
from Trade flow material included in the release.

## Per-step required fields

The Release 2 [Storefront pattern](../../../../../flows/trade/patterns/storefront/v1/pattern.yaml)
lists the required fields at each included API step.

## Used in

[Release 2 Trade flow](../../../../../flows/trade/README.md) — used by Storefront v1.

## Common rejection reasons

See the shared [policy registry](../../../../../../../policies/README.md) for registered
IRIs and the [Trade error registry](../../../../../../../errors/README.md) for included
errors.

## Changelog

| Version | Date | Summary |
|---|---|---|
| v1 | 2026-06-02 | Initial release |
| v1 | 2026-10-19 | `policies.settlement`: the seller's payout terms (`settlementBasis`, `settlementWindow`) per offer |
| v1 | 2026-11-15 | Added native ION offer customization groups and options |
| v1 | 2026-12-07 | Defined tax-inclusive catalogue list and selling price components, enforced by `ION-R2-TRD-0004`. |
| v1 | 2026-12-07 | Added offerType-selected grouped promotion mechanics and examples, with bundle consistency enforced by `ION-R2-TRD-0008`. |
| v1 | 2026-12-08 | Added a complete anonymous Offer example connecting tax-inclusive price components to the TradeConsideration tax breakup. |
| v1 | 2026-12-07 | Registered four draft seller-payout timing policies for the inline settlement terms. |
