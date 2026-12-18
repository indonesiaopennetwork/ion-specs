# Trade Storefront Pattern v1

This is the primary Release 2 reference flow for a consumer
purchasing a packaged physical product for delivery or self-pickup. It is the
recommended starting point for Release 2 implementers.

## API sequence

```text
BPP -> publish_catalog -> ION Catalogue Service
ION Catalogue Service -> on_discover -> BAP
BAP -> select -> BPP -> on_select
BAP -> init -> BPP -> on_init
BAP -> confirm -> BPP -> on_confirm
BPP -> on_status [PACKED, DISPATCHED, OUT_FOR_DELIVERY, DELIVERED]
Either initiates; BAP sends reconcile, BPP sends on_reconcile (PROPOSE / RESPOND / FINAL)
BAP -> support -> BPP -> on_support        (optional grievance, after on_confirm)
```

Release 2 does not include the former cross-cutting branches. Other Trade
patterns are included as reference profiles with narrower
implementation coverage. The `/raise` family is outside this flow.

## Settlement terms

The seller publishes the settlement terms with each offer in the catalog:

- the payout terms in `offerAttributes.policies.settlement`
  ([`IONTradeOffer`](../../../../../releases/release2/schema/extension/trade/TradeOffer/v1/README.md)):
  here `AFTER_DELIVERY` and `P1D`;
- the buyer finder fee it pays the buyer app on the offer's consideration,
  `considerationAttributes.buyerFinderFee`: here 3% of the item value
  (`PERCENT`, `ITEM_TOTAL`).

The BPP states the order's total buyer finder fee on the contract's price
consideration
([`IONTradeConsideration`](../../../../../releases/release2/schema/extension/trade/TradeConsideration/v1/README.md)
`buyerFinderFee.feeAmount`, the sum over the offers ordered) from `on_select`
on. Transaction messages carry an
[`IONPayment`](../../../../../releases/release2/schema/common/Payment/v1/README.md) declaration
in `Settlement.settlementAttributes`:

| Step | Sender | Carries |
|---|---|---|
| `init` | BAP | The payment method, quoted `amount`, `status: PENDING`, and the BAP account with `allocationFor: BAP` and `allocatedAmount: 2670` |
| `on_init` | BPP | The final `amount`, QRIS `methodDetail`, the echoed BAP allocation, and the BPP account with `allocationFor: BPP` and `allocatedAmount: 96120` |
| `confirm`, `on_confirm` | BAP, BPP | `status: PAID`, `paidAt`, `gatewayRef`, the amount paid, and both account allocations |

The account allocations make the intended payout split explicit in the
transaction: `2670 + 96120 = 98790`. The BAP allocation equals the contract
consideration's `buyerFinderFee.feeAmount`; the BPP receives the remainder.

The buyer's QRIS payment is held at the PJP, not in either participant's
account. Transaction messages do not carry participant entitlement arithmetic.
After delivery and the agreed settlement window, either participant may initiate. The example BPP proposal is `on_reconcile.json`, BAP response is `reconcile.json`, and BPP reaffirmation is `on_reconcile_final.json`. Only the final mutually accepted figures close reconciliation; see the core API. SEAM is outside R2.

## Grievance

Either participant may raise a grievance about the order after `on_confirm`.
Each `/support` and `/on_support` message carries one event as an
[`IONGrievance`](../../../../../releases/release2/schema/common/Grievance/v1/README.md) in
`message.support.supportAttributes`, the optional slot ION added to `Support`
in `ion-beckn.yaml`.

Returns and cancellations within the order's policy are not grievances: the
buyer app sends `update` for part of the order or `cancel` for the whole
contract. A grievance is raised when one of them goes wrong (the return is
rejected, the pickup never happens, the QC result is disputed or the refund
never arrives), and it links the return performance, refund settlement or
contract in `relatedReferences`.

The example is a buyer grievance: the packaged product arrived damaged, the seller offers
a partial refund and the buyer accepts it.

| Step | Sender | Example | Carries |
|---|---|---|---|
| `support` | BAP | [`support_OPENED.json`](../../../../../examples/release2/flows/trade/patterns/storefront/v1/support_OPENED.json) | Grievance `GRV-2026-00004400`, category `DAMAGED_ITEM`, against the seller, on line `L01` |
| `on_support` | BPP | [`on_support_ACKNOWLEDGED.json`](../../../../../examples/release2/flows/trade/patterns/storefront/v1/on_support_ACKNOWLEDGED.json) | Acknowledgement; the callback repeats the request's `messageId` |
| `on_support` | BPP | [`on_support_RESOLUTION_PROPOSED.json`](../../../../../examples/release2/flows/trade/patterns/storefront/v1/on_support_RESOLUTION_PROPOSED.json) | Version 1: refund 30000 on `L01`, borne by the BPP, `EXPLICIT_AGREEMENT` |
| `support` | BAP | [`support_RESOLUTION_DECIDED.json`](../../../../../examples/release2/flows/trade/patterns/storefront/v1/support_RESOLUTION_DECIDED.json) | Version 1 `ACCEPTED` as a whole |
| `on_support` | BPP | [`on_support_ACTION_COMPLETED.json`](../../../../../examples/release2/flows/trade/patterns/storefront/v1/on_support_ACTION_COMPLETED.json) | Refund executed on settlement `PAY-RFD-2026-00004400`, with its reference |
| `on_support` | BPP | [`on_support_RESOLVED.json`](../../../../../examples/release2/flows/trade/patterns/storefront/v1/on_support_RESOLVED.json) | Grievance `RESOLVED` with the full record |

With no objection within the objection period of
`ion://policy/grievance-sla.consumer.standard`, both participants treat the
grievance as closed without another message. The refund is not settled by the
grievance: its settlement is agreed in `reconcile` like any other. Other
cases (a seller grievance, a rejected version, a policy-authorized retry of a
return refund, a unilateral goodwill refund and an objection) are in the
[Grievance pack examples](../../../../../releases/release2/schema/common/Grievance/v1/README.md#examples).

## Included schema packs

### Trade

- [TradeProvider](../../../../../releases/release2/schema/extension/trade/TradeProvider/v1/README.md)
- [TradeResource](../../../../../releases/release2/schema/extension/trade/TradeResource/v1/README.md)
- [TradeOffer](../../../../../releases/release2/schema/extension/trade/TradeOffer/v1/README.md)
- [TradeCommitment](../../../../../releases/release2/schema/extension/trade/TradeCommitment/v1/README.md)
- [TradeConsideration](../../../../../releases/release2/schema/extension/trade/TradeConsideration/v1/README.md)
- [TradePerformance](../../../../../releases/release2/schema/extension/trade/TradePerformance/v1/README.md)
- [TradeParticipant](../../../../../releases/release2/schema/extension/trade/TradeParticipant/v1/README.md)
- [TradeContract](../../../../../releases/release2/schema/extension/trade/TradeContract/v1/README.md)
- [TradeSettlement](../../../../../releases/release2/schema/extension/trade/TradeSettlement/v1/README.md)
- [TradePerformanceStates](../../../../../releases/release2/schema/extension/trade/TradePerformanceStates/v1/README.md)

### Common

- [Address](../../../../../releases/release2/schema/common/Address/v1/README.md)
- [BusinessRegistration](../../../../../releases/release2/schema/common/BusinessRegistration/v1/README.md)
- [Payment](../../../../../releases/release2/schema/common/Payment/v1/README.md)
- [Tax](../../../../../releases/release2/schema/common/Tax/v1/README.md)
- [Settlement](../../../../../releases/release2/schema/common/Settlement/v1/README.md)
- [Grievance](../../../../../releases/release2/schema/common/Grievance/v1/README.md)

The reconcile phase uses the `/reconcile` and `/on_reconcile` endpoints of
[`core/api/v2.0.0/ion-additional.yaml`](../../../../../releases/release2/schema/core/README.md#settlement-reconciliation).

The earlier `localization`, `identity`, and `product-compliance` declarations were
not retained: Identity is represented by Business Registration, while the copied
Storefront payload carries its relevant localized descriptors and regulatory
properties through Beckn descriptors and TradeResource rather than separate
attribute blocks.

## Focused examples

The coupon scenario is intentionally limited to the messages needed to explain
the concept:

- [`catalog_publish_coupon.json`](../../../../../examples/release2/flows/trade/patterns/storefront/v1/catalog_publish_coupon.json) publishes
  coupon code `HEMAT20` as a `VOUCHER` offer with its eligibility and discount
  mechanics.
- [`on_select_coupon.json`](../../../../../examples/release2/flows/trade/patterns/storefront/v1/on_select_coupon.json) shows the coupon
  applied to a qualifying order through a `DISCOUNT` breakup line and
  `appliedVouchers` attribution.

The bundle scenario is likewise limited to two messages:

- [`catalog_publish_bundle.json`](../../../../../examples/release2/flows/trade/patterns/storefront/v1/catalog_publish_bundle.json)
  publishes a `BUNDLE` offer whose `resourceIds` match its component resources
  and whose inherited `price` is the total bundle price.
- [`on_select_bundle.json`](../../../../../examples/release2/flows/trade/patterns/storefront/v1/on_select_bundle.json) retains both bundle
  components and their quantities in the commitment while quoting one bundle
  price for the order.

The self-pickup scenario uses only the steps where pickup capabilities are
advertised, selected, or confirmed:

- [`on_select_self_pickup.json`](../../../../../examples/release2/flows/trade/patterns/storefront/v1/on_select_self_pickup.json) confirms
  the supported modes, available pickup location and preparation SLA; it does
  not select a mode, and its quote has no `DELIVERY_CHARGE` breakup line.
- [`init_self_pickup.json`](../../../../../examples/release2/flows/trade/patterns/storefront/v1/init_self_pickup.json) shows the BAP choosing
  `SELF_PICKUP` and the provider location through `fulfillingLocationId`, without
  sending delivery-route stops.
- [`on_confirm_self_pickup.json`](../../../../../examples/release2/flows/trade/patterns/storefront/v1/on_confirm_self_pickup.json) issues
  the `selfPickupCode` presented at the pickup counter and intentionally carries
  neither `deliveryOtp` nor delivery-route stops.

The delivery-speed scenario needs only the quote that advertises the choices:

- [`on_select_delivery_speed.json`](../../../../../examples/release2/flows/trade/patterns/storefront/v1/on_select_delivery_speed.json)
  returns `STANDARD` and `EXPRESS` performances offering DELIVERY for the same
  commitment and quoted price. Their unique Performance ids, service levels,
  and SLAs identify mutually exclusive options; the BAP returns the chosen
  Performance id with `performanceMode: DELIVERY` in `init`.

The post-confirmation examples are complete wire-message sequences derived from
the Storefront baseline:

- [`return/`](../../../../../examples/release2/flows/trade/patterns/storefront/v1/return/README.md) contains the BAP-originated
  preview, accepted return, committed Contract, and later completed refund.
- [`substitution/`](../../../../../examples/release2/flows/trade/patterns/storefront/v1/substitution/README.md) contains the
  BPP-originated substitution preview, explicit BAP acceptance, and committed
  Contract.

Use [`pattern.yaml`](pattern.yaml) as the per-step requirements reference. The
mutable companion tree contains the Release 2 example messages. These examples
may evolve after publication while continuing to target the frozen Release 2
contracts.

See [common lifecycle rules](../../../R2-lifecycle-rules.md) and [common branches](../../../R2-branch-rules.yaml) for optional post-confirmation workflows.
