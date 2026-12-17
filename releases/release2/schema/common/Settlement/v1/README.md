# ION Settlement v1

Attribute pack: `IONSettlementReconciliation`, the participant-entitlement
snapshot carried in `/reconcile` and `/on_reconcile`, and the `SettlementBasis`
and `SettlementWindow` definitions used by the offer's settlement policy
(`IONTradeOffer.policies.settlement`).

Public URLs:

```text
https://schema.ion.id/release2/schema/common/Settlement/v1/attributes.yaml
https://schema.ion.id/release2/schema/common/Settlement/v1/context.jsonld
```

## Attaches to

`beckn:Settlement.settlementAttributes` in the `/reconcile` and
`/on_reconcile` messages of
[`core/api/v2.0.0/ion-additional.yaml`](../../../core/README.md#settlement-reconciliation).
Transaction messages use
[`IONPayment`](../../Payment/v1/README.md) in the same attachment point.

## `IONSettlementReconciliation`

The figures are each participant's own calculation of the two entitlements:
`commission` is the BAP's and `netPayable` the BPP's. Balancing rule:
`netPayable = orderAmount − commission − withholdingAmount − refundAmount`,
plus the `effectOnNetPayable` of each `breakup` entry with `includedIn:
ADDITIONAL`.

| Field | Meaning |
|---|---|
| `collectedBy` | Informational: whose checkout collected the payment (`IONPayment.collectedBy`) |
| `currency` | ISO 4217 code for all amounts (`IONPayment.currency`; `IDR`) |
| `method`, `paymentRail`, `timing`, `status`, `paidAt`, `gatewayRef`, ... | The payment (`IONPayment` definitions) |
| `orderDate` | Order creation date in Asia/Jakarta time |
| `orderAmount` | Gross amount the buyer pays for this settlement; the amount paid from `confirm` on |
| `commission` | The BAP's entitlement. Equals `buyerFinderFee.feeAmount` on the contract's price consideration in force |
| `withholdingAmount` | Amount kept back from the BPP's side, for example against returns |
| `refundAmount` | Total refunded to the buyer |
| `netPayable` | The BPP's total entitlement, before it splits it among its recipients |
| `recoveryAmount` | On a correction, an amount owed back; amounts are never negative |
| `breakup[]` | Optional itemization: `{code, includedIn, amount, effectOnNetPayable, referenceId}` |
| `collections[]` | Optional: who collected the buyer's money, how and how much (cash on delivery, credit, transfer, partial or mixed) |
| `settlementObligations[]` | Optional, informational: who is expected to pay whom |
| `settlementAccounts[]` | Payout accounts copied into reconciliation for SEAM verification; the BAP account is required when `commission` > 0, and the BPP may split `netPayable` among recipients |
| `relatedSettlementId`, `adjustmentType` | On a correction settlement, the earlier settlement it adjusts and how |
| `accord` | RESPOND and FINAL on either endpoint; absent in PROPOSE. True matches preceding figures, false disputes or leaves pending. FINAL by initiator is required for agreement. |
| `dueDate` | Payout due date, from the offers' `policies.settlement`; either participant may state it, required when `accord` is `true` |
| `dispute` | `{code, field, referenceId, description}`; required when `accord` is `false` |

Every amount is a `ReconAmount` with `value` and, in a RESPOND message, a
`diffValue` (the answering participant's value minus the value it answers)
when the two differ. No tax is withheld from payouts in Release 2.

### Dispute codes

| Outcome | Codes |
|---|---|
| Pending — sent again later | `SETTLEMENT_WINDOW_NOT_REACHED`, `AWAITING_INFORMATION` |
| Disputed | `ORDER_AMOUNT_MISMATCH`, `COMMISSION_MISMATCH`, `WITHHOLDING_MISMATCH`, `REFUND_MISMATCH`, `TAX_MISMATCH`, `ADJUSTMENT_MISMATCH`, `MISSING_CONTRACT`, `MISSING_SETTLEMENT`, `DUPLICATE_SETTLEMENT`, `OTHER` |

`dispute.field` names the figure in dispute when there is one, for example
`commission` or a `breakup` code: two participants can match on `netPayable`
yet disagree on what makes it up.

### Breakup

| `includedIn` | Meaning |
|---|---|
| `COMMISSION`, `WITHHOLDING`, `REFUND` | Explains part of that amount; not deducted again |
| `ADDITIONAL` | Not part of those amounts; changes `netPayable` by `effectOnNetPayable` (negative for a fee or penalty charged to the BPP, positive for a credit) |

Codes: `PPN` (value-added tax), `PPH` (income-tax withholding),
`PAYMENT_FEE`, `SELLER_APP_FEE`, `NETWORK_FEE`, `LOGISTICS`,
`SELLER_FUNDED_DISCOUNT`, `BUYER_APP_SUBSIDY`, `PENALTY`, `COMPENSATION`,
`CANCELLATION`, `RETURN`, `FORCED_REFUND`, `CHARGEBACK`, `CORRECTION`,
`OFFSET`, `ROUNDING`, `OTHER`. Tax entries only explain the figures.

### Corrections

A refund, chargeback or reversal after payout is a new settlement with its own
`Settlement.id`, `relatedSettlementId` pointing to the earlier one and an
`adjustmentType` (`CORRECTION`, `REFUND`, `CHARGEBACK`, `REVERSAL`, `PENALTY`,
`OTHER`). The earlier settlement is not sent or paid again. An amount owed back
goes in `recoveryAmount`.

### The BPP's split

`settlementAccounts[]` entries with `allocationFor: BPP` and an
`allocatedAmount` split `netPayable` among the BPP's recipients: `holderRole`
`SELLER`, `LOGISTICS`, `PROVIDER`, `OTHER` (with `holderId`), or `BPP` for the
part it keeps. A complete split adds up to `netPayable`. The BAP's `accord`
covers the BPP's total, not the split or its accounts; SEAM verifies the
accounts before any payout.

## Transaction and reconciliation objects

Transaction messages and reconciliation messages use different extension
objects at `Settlement.settlementAttributes`:

| Step | Extension object | Carries |
|---|---|---|
| `init`, `on_init` | `IONPayment` | Buyer-facing method, instructions, `amount`, status and applicable payout accounts |
| `confirm`, `on_confirm`, status and update actions | `IONPayment` | Payment status, confirmation references, invoice or refund information |
| `/reconcile` | `IONSettlementReconciliation` | BAP figures, proposal/response/final according to phase |
| `/on_reconcile` | `IONSettlementReconciliation` | BPP figures, proposal/response/final according to phase |

The reconciliation object may repeat payment-identifying fields such as
`method`, `paymentRail`, `collectedBy`, `status`, `paidAt`, and `gatewayRef` by
reference to the `IONPayment` definitions. Transaction messages do not carry
`orderAmount`, `commission`, `netPayable`, `accord`, or other
reconciliation-only fields.

Each reconciliation figure has a counterpart in the last `IONPayment` the
transaction carried. A participant computes its figures from the final
contract state; where they differ from the transaction values, the figures in
`/reconcile` and `/on_reconcile` are what `accord` or the dispute covers.

| `IONSettlementReconciliation` | `IONPayment` in the transaction |
|---|---|
| `orderAmount.value` | `amount` |
| `refundAmount.value` | `refund.refundAmount` (cumulative), or 0 without a refund |
| `commission.value` | `allocatedAmount` of the account with `allocationFor: BAP` |
| `netPayable.value` | Sum of `allocatedAmount` over the accounts with `allocationFor: BPP` |
| `withholdingAmount.value` | No counterpart: determined at reconciliation |
| `method`, `paymentRail`, `paymentGatewayProvider`, `methodDetail`, `timing`, `status`, `paidAt`, `gatewayRef`, `collectedBy`, `currency`, `settlementAccounts` | The same fields, by reference to the `IONPayment` definitions |

## Settlement terms

The terms are not on the settlement object. The seller publishes them with
each offer:

- **Payout terms** — `offerAttributes.policies.settlement` (`IONTradeOffer`):
  `settlementBasis` (a `SettlementBasis` defined here) and `settlementWindow`
  (a `SettlementWindow`). The payout falls due `settlementWindow` after the
  `settlementBasis` event; when an order has several offers, the term giving
  the latest due date applies to the contract. When the contract is cancelled
  before its basis event, the cancellation takes its place: the payout falls
  due `settlementWindow` after the cancellation.
- **Commission** — the buyer finder fee on each offer's consideration
  (`considerationAttributes.buyerFinderFee`, `IONTradeConsideration`): one fee
  per offer. The BPP states the contract's total, summed over every offer
  still ordered, on the contract's price consideration
  (`buyerFinderFee.feeAmount`), and the settlement's `commission` equals it.

Earlier versions carried `settlementBasis`, `settlementWindow` and `finderFee`
on this object. `additionalProperties` is `true`, so orders that still carry
them stay valid; new settlement objects omit them.

Settlement accounts and payment-identifying fields reuse the
[`IONPayment`](../../Payment/v1/README.md) definitions and JSON-LD IRIs.
`orderAmount` is the reconciliation network order amount corresponding to the
transaction's `IONPayment.amount`. It excludes BAP-owned
`IONPayment.customerCharges[]`, which are available only for `COST_PLUS` Trade
contracts and never participate in BAP/BPP reconciliation.

## Examples

- [`examples/settlement-reconciliation.json`](examples/settlement-reconciliation.json)
  — one `IONSettlementReconciliation` bag for a paid QRIS order, with
  `accord: true`.
- The reconcile message examples are in
  [`examples/release2/core/api/v2.0.0/reconcilliation/`](../../../../../../examples/release2/core/api/v2.0.0/reconcilliation/README.md).

## Changelog

| Version | Date | Summary |
|---|---|---|
| v1 | 2026-10-14 | Initial release: `IONSettlementReconciliation` attribute pack, used by the `/reconcile` and `/on_reconcile` endpoints in `core/api/v2.0.0/ion-additional.yaml` |
| v1 | 2026-10-19 | Settlement terms moved to the offer: `settlementBasis` and `settlementWindow` to `IONTradeOffer.policies.settlement`, the finder fee to `IONTradeConsideration.buyerFinderFee` on each offer's consideration (the order's total in `buyerFinderFee.feeAmount` on the contract's). `finderFee`, `settlementBasis`, `settlementWindow` and `FinderFee` removed from this pack |
| v1 | 2026-10-19 | Agreement per settlement. Added `orderDate`, `recoveryAmount`, `breakup`, `collections`, `settlementObligations`, `relatedSettlementId` and `adjustmentType`; `Dispute` gains `field` and `referenceId`, and its codes became an enum separating pending from disputed |
| v1 | 2026-12-16 | Clarified that `orderAmount` excludes COST_PLUS BAP-owned `IONPayment.customerCharges[]` |
| v1 | 2026-12-02 | Restricted `IONSettlementReconciliation` usage to `/reconcile` and `/on_reconcile`; transaction messages use `IONPayment` |


R2 role-bound phase rules in [core API](../../../core/README.md) override older two-message descriptions. Only FINAL establishes commercial agreement; the two parties may negotiate commission adjustments. SEAM is downstream.
