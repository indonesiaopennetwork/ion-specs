# Trade R2 CRC applicability

| CRC | Meaning | Pattern |
|---|---|---|
| TRC-restaurant-ordering | Prepared food ordered for delivery or pickup | OFD, including cloud kitchens |
| TRC-food-bev | Packaged food and beverage, groceries | Storefront, marketplaces, QC; also packaged items within a same-provider OFD order |
| HSC-restaurant-ordering | Legacy food-ordering classification | Do not use for new R2 orders |
| HSC-restaurant | Table reservations and dine-in experiences | Hospitality, not this Trade release |

For new OFD resources use the first code, not a new CRC per business model. Other Trade CRCs retain existing guidance. Detailed product categorisation uses approved taxonomy refs. Location roles identify dark stores and shared kitchens; they are not CRCs. No new mandatory CRC for legacy Storefront. Routing configuration must be updated and tested by the network deployment team; Release 1 remains immutable.
