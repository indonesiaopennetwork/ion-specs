# Trade Online Food Delivery (OFD) Pattern v1

This Release 2 flow covers food and drink prepared after confirmation by a
restaurant, cafe, quick-service outlet or cloud kitchen, for delivery or
self-pickup. Online food delivery is part of the Trade sector. Packaged food
sold from stock uses Storefront.

## API sequence

```text
BPP -> publish_catalog -> ION Catalogue Service
ION Catalogue Service -> on_discover -> BAP
BAP -> select -> BPP -> on_select
BAP -> init -> BPP -> on_init
BAP -> confirm -> BPP -> on_confirm
BAP -> cancel -> BPP -> on_cancel          (free, before PREPARING)
BPP -> on_status [PREPARING, READY, DISPATCHED, OUT_FOR_DELIVERY, DELIVERED]
```

## What a food catalog carries

| Level | Field | Rule |
|---|---|---|
| Provider | `providerCategories` | for example `RESTAURANT` or `CLOUD_KITCHEN` |
| Provider | `averagePreparationTime`, `operatingHours` | required |
| Resource | `preparationTime`, `menuCategory` | required for items prepared to order |
| Resource | `food.classification` | required |
| Resource | `food.allergens` | required when the item contains a listed allergen |
| Offer | `customization.groups` | required for `COMPOSED` and `WITH_EXTRAS` items |

`packagedGoodsDeclaration` does not apply to a meal prepared to order. A
packaged item on the same menu, such as bottled water, carries it.

A `food.classification` value such as `HALAL` is a claim. Publish it only when
the seller holds the evidence for it.

## Policies

Free cancellation until the first `PREPARING` status:
`ion://policy/cancel.mto.nofee-before-prepare`. The examples declare no
change-of-mind returns (`ion://policy/return.standard.none`). Complaints about
wrong, missing or unsafe food go through support and the grievance policy.

Release 2 has no food-specific return or remedy policy.

## Examples

See [`examples/`](examples/). The merchant and its data are fictional.

## Included schema packs

### Trade

- [TradeProvider](../../../../../schema/extension/trade/TradeProvider/v1/README.md)
- [TradeResource](../../../../../schema/extension/trade/TradeResource/v1/README.md)
- [TradeOffer](../../../../../schema/extension/trade/TradeOffer/v1/README.md)
- [TradeCommitment](../../../../../schema/extension/trade/TradeCommitment/v1/README.md)
- [TradeConsideration](../../../../../schema/extension/trade/TradeConsideration/v1/README.md)
- [TradePerformance](../../../../../schema/extension/trade/TradePerformance/v1/README.md)
- [TradeContract](../../../../../schema/extension/trade/TradeContract/v1/README.md)
- [TradeSettlement](../../../../../schema/extension/trade/TradeSettlement/v1/README.md)
- [TradePerformanceStates](../../../../../schema/extension/trade/TradePerformanceStates/v1/README.md)

### Common

- [Address](../../../../../schema/common/Address/v1/README.md)
- [BusinessRegistration](../../../../../schema/common/BusinessRegistration/v1/README.md)
- [Payment](../../../../../schema/common/Payment/v1/README.md)
- [Tax](../../../../../schema/common/Tax/v1/README.md)

Use [`pattern.yaml`](pattern.yaml) as the per-step requirements reference.
