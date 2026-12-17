# Release 2 Trade flows

Release 2 previously included seven flows. This draft adds two reference profiles pending full validation. Storefront is the primary
reference profile and the recommended starting point. The other profiles
are reference profiles with narrower implementation coverage:

- [`storefront/v1`](patterns/storefront/v1/) — a standard B2C purchase of a
  packaged physical product, from catalog publication through delivery.
- [`made-to-order/v1`](patterns/made-to-order/v1/) — goods prepared or assembled
  after confirmation, with preparation states and a concrete cancellation
  policy that closes at `PREPARING`.
- [`live-commerce/v1`](patterns/live-commerce/v1/) — standard Beckn commerce
  initiated from live, OTT, social, or attributed content, with time-bounded
  offers and source attribution.
- [`digital-goods/v1`](patterns/digital-goods/v1/) — electronically delivered
  vouchers and subscriptions using the Digital Goods performance states,
  without a physical shipping leg.
- [`business-procurement/v1`](patterns/business-procurement/v1/) — registered
  business wholesale procurement with minimum quantities, purchase-order
  linkage, tax invoicing, and upfront payment.
- [`marketplace-inhouse/v1`](patterns/marketplace-inhouse/v1/) — first-party or
  consignment marketplace commerce fulfilled from marketplace-held inventory.
- [`marketplace-listed/v1`](patterns/marketplace-listed/v1/) — third-party
  merchant listings with the responsible seller BPP.

- [`quick-commerce/v1`](patterns/quick-commerce/v1/) — rapid retail, including dark stores.
- [`online-food-delivery/v1`](patterns/online-food-delivery/v1/) — prepared food, including cloud kitchens.

The remaining root Trade patterns and variants are non-normative work in
progress. Subscription requires non-Beckn actions. The legacy Trade Cross-Border
pattern was not migrated because it has not been reconciled with the now-included
Logistics cross-border pattern and its separate transaction boundary. Government
and both auction patterns lack standalone schemas for their defining wire objects
and currently use ad hoc tags. They were reviewed but not copied into Release 2.

All included patterns use only the nine Release 2 Trade packs and the included
Address, Business Registration, Payment, and Tax common packs. Individual flows
declare the subset they require. Their schema and context references remain
inside Release 2.

## Included variants

- [`variants/during-transaction/v1`](variants/during-transaction/v1/) — six
  transaction-time branches covering fulfilment-mode selection, BAP prepayment,
  two COD collection models, multi-performance fulfilment, and cancellation-fee
  display. Four incompatible source sub-branches are explicitly excluded in the
  variant definition.
- [`variants/cancellation/v1`](variants/cancellation/v1/) — cancellation of a
  confirmed contract: an optional preview, buyer full and partial cancellation,
  rejection under the offer's cancellation policy, and seller-initiated
  cancellation, each with example messages.

Other root variants remain non-normative until they are reviewed individually.


- [`quick-commerce/v1`](patterns/quick-commerce/v1/) — rapid fulfilment and dark stores.
- [`online-food-delivery/v1`](patterns/online-food-delivery/v1/) — prepared food, kitchen stages, pickup and cloud kitchens.

[R2 common lifecycle rules](R2-lifecycle-rules.md) define the agreed new business behaviours and explicitly identify wire-level gates.

Review [common lifecycle rules](R2-lifecycle-rules.md), [branch rules](R2-branch-rules.yaml),
[CRC guidance](CRC-R2.md), the Storefront
[return](../../../../examples/release2/flows/trade/patterns/storefront/v1/return/README.md) and
[substitution](../../../../examples/release2/flows/trade/patterns/storefront/v1/substitution/README.md) message
sequences, and the non-wire
[branch-rule fixtures](../../../../tools/trade/fixtures/README.md).

Individual attribute-object examples live beside their owning schema packs in
`schema/extension/trade/*/v1/examples/`. Mutable complete pattern and variant wire
messages live in the repository-level
[`examples/release2/`](../../../../examples/release2/README.md) companion tree.
The normative pattern, profile, and requirements remain in this release.
