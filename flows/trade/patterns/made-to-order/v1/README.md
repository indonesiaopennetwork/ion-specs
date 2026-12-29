# Trade Made-to-Order Pattern v1

This Release 2 flow covers goods prepared or assembled after confirmation:
custom bakery products, packaged meal kits, tailoring, custom furniture, and
other made-to-order FMCG. Restaurant meals and cloud-kitchen orders belong to
Hospitality and are outside Release 2.

## API sequence

```text
BPP -> publish_catalog -> ION Catalogue Service
ION Catalogue Service -> on_discover -> BAP
BAP -> select -> BPP -> on_select
BAP -> init -> BPP -> on_init
BAP -> confirm -> BPP -> on_confirm
BPP -> on_status [PREPARING, READY, DISPATCHED, OUT_FOR_DELIVERY, DELIVERED]
```

Compared with Storefront, the provider and each resource declare preparation
durations. The concrete cancellation policy
`ion://policy/cancel.mto.nofee-before-prepare` permits free cancellation until
the first `PREPARING` status.

Release 2 does not include the former cross-cutting branches. In particular,
`raise` and `reconcile` behavior is outside this flow.

## Included schema packs

### Trade

- [TradeProvider](../../../../../releases/release2/schema/extension/trade/TradeProvider/v1/README.md)
- [TradeResource](../../../../../releases/release2/schema/extension/trade/TradeResource/v1/README.md)
- [TradeOffer](../../../../../releases/release2/schema/extension/trade/TradeOffer/v1/README.md)
- [TradeCommitment](../../../../../releases/release2/schema/extension/trade/TradeCommitment/v1/README.md)
- [TradeConsideration](../../../../../releases/release2/schema/extension/trade/TradeConsideration/v1/README.md)
- [TradePerformance](../../../../../releases/release2/schema/extension/trade/TradePerformance/v1/README.md)
- [TradeContract](../../../../../releases/release2/schema/extension/trade/TradeContract/v1/README.md)
- [TradeSettlement](../../../../../releases/release2/schema/extension/trade/TradeSettlement/v1/README.md)
- [TradePerformanceStates](../../../../../releases/release2/schema/extension/trade/TradePerformanceStates/v1/README.md)

### Common

- [Address](../../../../../releases/release2/schema/common/Address/v1/README.md)
- [BusinessRegistration](../../../../../releases/release2/schema/common/BusinessRegistration/v1/README.md)
- [Payment](../../../../../releases/release2/schema/common/Payment/v1/README.md)
- [Tax](../../../../../releases/release2/schema/common/Tax/v1/README.md)

Use [`pattern.yaml`](pattern.yaml) as the per-step requirements reference.
