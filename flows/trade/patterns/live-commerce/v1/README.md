# Trade Live Commerce Pattern v1

This Release 2 flow covers physical-goods purchases initiated from a live stream,
OTT shoppable moment, social-commerce surface, or attributed content link. It
uses only the standard Beckn catalog, `select`, `init`, `confirm`, and status
actions.

## API sequence

```text
BPP -> publish_catalog -> ION Catalogue Service
ION Catalogue Service -> on_discover -> BAP
BAP -> select -> BPP -> on_select
BAP -> init -> BPP -> on_init
BAP -> confirm -> BPP -> on_confirm
BPP -> on_status [PACKED, DISPATCHED, OUT_FOR_DELIVERY, DELIVERED]
```

The Offer carries a Beckn `TimePeriod` validity window plus Release 2 TradeOffer
reservation, stock-cap, per-user-cap, and queue fields. `TradeContract.source`
records channel-neutral session, content, creator, affiliate, and platform
attribution.

Use `source.channel = STREAMING_COMMERCE` for live or OTT content and
`SOCIAL_COMMERCE` for social or affiliate content. The more specific source is
carried by the other `source` fields.

## Release 2 boundary

Group-buy states are excluded because they are not present in the standard Trade
performance state machine. Creator-specific commission breakup enums and
reconciliation amounts are also excluded; `TradeConsideration` supports the
standard Beckn breakup types only. The former cross-cutting variants and their
actions are not part of this flow.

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
