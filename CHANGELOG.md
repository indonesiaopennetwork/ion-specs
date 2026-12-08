# ION Network Specification — Changelog

## Release 2 — Draft (21 November 2026)

Release 2 was opened from the published Release 1 baseline. It is mutable,
unchannelled, and uses the `https://schema.ion.id/release2/` namespace.

### Online food delivery in Trade

- New Trade pattern `online-food-delivery/v1` with example messages. Online
  food ordering moves from Hospitality to Trade in Release 2. Table reservation
  and dine-in stay in Hospitality.
- `food-qsr` moves from the Storefront profile to the new pattern.
- New draft policy `warranty.manufacturer.18m-distance-service`.
- Trade pattern requirements no longer list `context.domain` or
  `context.location.city.code`, which the Context schema does not define.
  Performance status paths now read `status.code`.

### IONPayment in Trade transactions

- Trade transaction messages (`init` through `on_cancel` and `on_update`) carry
  `IONPayment` (`common/Payment/v1`) in `Settlement.settlementAttributes`;
  `IONSettlementReconciliation` (`common/Settlement/v1`) is used only in
  `/reconcile` and `/on_reconcile`. Release 1 implementations that send
  `IONSettlementReconciliation` in transaction messages fail Release 2
  validation.
- The intended payout split moves to `settlementAccounts[].allocationFor` and
  `allocatedAmount`; from `on_init` on, the BAP and BPP allocations plus
  `refund.refundAmount` equal `amount`. Cancellations record the cumulative
  refund in `IONPayment.refund` with status `REFUNDED` or
  `PARTIALLY_REFUNDED`.
- `IONPayment` now requires `amount` once `status` is `PAID`, `REFUNDED` or
  `PARTIALLY_REFUNDED`, and `refund` once it is `REFUNDED` or
  `PARTIALLY_REFUNDED`.
- `common/Payment/v1/schema.json` is regenerated from `attributes.yaml`: its
  definitions are under `$defs` with the root `$ref` pointing to
  `#/$defs/IONPayment` (title `Payment Declaration`), instead of a top-level
  `PaymentDeclaration` object. Tools that addressed the old top-level
  `properties` must follow the `$ref`.
- The Settlement pack README maps each reconciliation figure to its
  `IONPayment` counterpart.

## Release 1 — Published (21 November 2026)

The first permanent integer release is published under `releases/release1/` and
assigned directly to the `current` channel under the inaugural-release exception.
Its included baseline is the standalone Trade schemas, the
four common packs required by Trade, pinned vendored Beckn dependencies, the
approved Trade flows, and 10 Trade errors whose targets are included in the
release. The 67 Trade or cross-sector policy terms are maintained in the shared
root registry outside the release cycle. Hospitality, Finance, other Trade flows,
and errors tied to those flows remain explicitly excluded.

On 16 October 2026, Logistics was reopened as `review-required` in the still-draft
Release 1 manifest. This scope transition starts an independent migration and
does not add or validate any Logistics artifact by itself. The migration uses the
legacy ION Logistics material as its functional input and the pinned Beckn
Protocol v2 core as its normative parent; the incomplete external Beckn Logistics
domain repository is not a Release 1 dependency.

Release-owned schema content is grouped under `releases/release1/schema/`:
`core/`, `common/`, `extension/`, and `vendored/` are peers there, while
`flows/` and `errors/` remain peers of `schema/` at the release root.

### Order grievances in support and on_support (3 November 2026)

Adds order-level grievance handling (issue #28), from the ION support
grievance design package:

- New common pack `common/Grievance/v1`: `IONGrievance`, one event of a
  grievance raised by the buyer side or the seller side about one order
  (`OPENED`, `ACKNOWLEDGED`, `STATUS_CHANGED`, `RESOLUTION_PROPOSED`,
  `RESOLUTION_DECIDED`, `ACTION_COMPLETED`, `RESOLVED`, `OBJECTION`,
  `CLOSED`). It carries one versioned resolution at a time, accepted or
  rejected as a whole; three authorization routes (`EXPLICIT_AGREEMENT`,
  `POLICY_AUTHORIZED` with a policy and a verification, `UNILATERAL` with a
  funding participant); money terms with their allocation basis; and the
  execution reference of each action.
- It attaches to `Support.supportAttributes`, the optional slot that ION added
  to `ion-beckn.yaml` (Beckn 2.0.0 does not have it; proposed to Beckn in PR
  #204). `Support.channels[]` keeps its meaning: the contact channels.
- Returns and cancellations within the order's policy use `update` (part of
  the order) and `cancel` (the whole contract), not `support`. A grievance
  about one that went wrong (`RETURN_REJECTED`, `RETURN_PICKUP_FAILED`,
  `RETURN_QC_DISPUTED`, `REFUND_NOT_RECEIVED`) must link the return
  performance, refund settlement or contract in `relatedReferences`, and a
  refund that completes an existing one reuses its `Settlement.id`
  (`settlementRef`) so that SEAM does not count it twice.
- Statuses `OPEN`, `IN_PROGRESS`, `RESOLVED`, `CLOSED` are ION-defined and
  provisional. A resolved grievance with no objection within the grievance SLA
  policy's objection period is deemed closed without a message; neither a
  resolution nor closure is agreement on the settlement, which stays in
  `reconcile`.
- Storefront: new Grievance phase with six example messages (a buyer
  grievance resolved by an accepted partial refund); `Grievance/v1` added to
  the pattern's schema packs.
- Style guide: `Support.supportAttributes` listed as an attachment point.
- Not included: the proposed grievance SLA and resolution-authorization
  policies, which need Council approval; no `raise` / `on_raise` API, formal
  disputes go to the ION SATU portal.

### Trade cancellation flow (2 November 2026)

New variant `flows/trade/variants/cancellation/v1`, applicable to every
included Trade pattern, for cancelling a confirmed contract before delivery:

- `preview` (optional): `cancel` / `on_cancel` with `context.try: true`; the
  BPP returns the fee and refund the cancellation would give and changes
  nothing.
- `buyer-full` and `buyer-partial`: `cancel` / `on_cancel`, with
  `contractAttributes.cancellation.reason` and, for a partial cancellation,
  `commitmentIds`. Cancelled commitments become `CLOSED`; the price
  consideration is closed and, when items remain, replaced by one pricing them
  with the delivery charge and a recomputed `buyerFinderFee.feeAmount`; the
  offer's `policies.cancellation.fee` (of the amount paid, with tax; the
  policy's `cancellationFee` when the offer states none) is its own
  consideration with a `CANCELLATION_FEE` line; the payment settlement's
  `commission`, `refundAmount` and `netPayable` are updated. After payout the
  refund is a correction settlement (`adjustmentType` `REFUND`).
- `rejected`: `on_cancel` with an `AsyncError`
  (`POL_CANCELLATION_NOT_ALLOWED`, `BIZ_INVALID_CANCELLATION_REASON`,
  `BIZ_ALREADY_CANCELLED`) when the offer's cancellation policy does not allow
  it.
- `seller-initiated`: a proactive `on_update`, with no buyer fee and one of
  eight seller reason codes; a penalty for a code without valid cause is
  applied at reconciliation.

Eight example messages cover the sub-branches. Cancelling some units of a
commitment (an update), technical cancellation after a failed confirm, and
forced cancellation are excluded.

`common/Settlement/v1`: `SettlementBasis` and `dueDate` now state that when a
contract is cancelled before its basis event, the cancellation takes its
place, so the payout falls due `settlementWindow` after the cancellation.
Description only; no change to the schema's shape.

### Buyer business registration optional for consumers (29 October 2026)

A consumer buyer no longer has to send business registration numbers to place
an order:

- Storefront and Made-to-Order `confirm` no longer require
  `contractAttributes.buyerBusinessRegistration.npwp` and `.nib`.
  `buyerBusinessRegistration` is now a conditional field, sent only when the
  buyer is a business or asks for a tax invoice. Business Procurement still
  requires it.
- The Storefront `confirm` and `on_confirm` examples show a consumer buyer
  without business registration.
- `IONBusinessRegistration` (`common/BusinessRegistration/v1`): the `npwp`,
  `nib` and `nikNumber` descriptions and the README field table now say these
  are required per flow pattern, not of consumer buyers. The schema itself is
  unchanged; `nikNumber` is still required when `businessType` is `PERORANGAN`.

Compatibility: this removes required fields, so validation is relaxed and
messages that still send them stay valid. An implementation that relied on
receiving the buyer's NPWP or NIB in Storefront or Made-to-Order `confirm` must
stop requiring them.

### Delivery fee on the offer (23 October 2026)

- `IONTradeConsideration.deliveryFee` (`TradeConsideration/v1`, new
  `IONDeliveryFee`): the charge for the seller's own delivery, `amount` per
  order, on an offer's consideration. For a `DELIVERY` order the BPP charges
  the highest amount among the offers ordered, once, as a `DELIVERY_CHARGE`
  breakup line on the contract's price consideration, included in
  `totalAmount`; none for `SELF_PICKUP`. The line stays while any item is
  still ordered and is refunded once none is; it is not part of the buyer
  finder fee base.
  Additive; no existing field changes.

### Settlement terms on the offer (19 October 2026)

The settlement terms moved from the settlement object to what the seller
publishes with each offer:

- `IONTradeOffer.policies.settlement` (`TradeOffer/v1`): the seller's payout
  terms, `settlementBasis` and `settlementWindow`. With several offers in an
  order, the term giving the latest due date applies.
- `IONTradeConsideration.buyerFinderFee` (`TradeConsideration/v1`, new
  `IONBuyerFinderFee`): the buyer finder fee the seller pays the buyer app.
  On each offer's consideration, one fee per offer: `feeType` (`PERCENT` or
  `AMOUNT` per unit sold), `feeValue`, and `appliesTo` for `PERCENT`
  (`ITEM_TOTAL` or `ORDER_TOTAL`). On the contract's price consideration,
  `feeAmount`: the order's total over the offers still ordered, set by the BPP
  in `on_select` and `on_init` and recomputed in `on_cancel` and `on_update`.
- `IONSettlementReconciliation` (`common/Settlement/v1`): `finderFee`,
  `settlementBasis`, `settlementWindow` and the `FinderFee` definition are
  removed; `commission.value` equals the contract consideration's
  `buyerFinderFee.feeAmount`. Older orders that still carry the removed fields stay
  valid (`additionalProperties: true`).
- Updated the Storefront pattern, the reconciliation API examples and the pack
  READMEs and examples.
- The fee fields are named `feeType`, `feeValue`, `appliesTo` and
  `feeAmount`, as `FinderFee` was, so their top-level JSON-LD terms (required
  by the testbed schema validator for every property) do not redefine `type`,
  `value` or `amount` elsewhere in the pack (for example `breakup[].type`).

### Reconciliation agreed per settlement (19 October 2026)

Changes from the reconciliation review package, in
`core/api/v2.0.0/ion-additional.yaml` and `common/Settlement/v1`:

- Agreement is per settlement. An agreed settlement goes on to SEAM whatever
  happens to the others; `reconciliationStatus` only summarizes the answer
  (`DISPUTED` if any is disputed, otherwise `PENDING` if any is pending).
  Only disputed and pending settlements are sent again. **Breaking.**
- `reconciliationId` is removed. `context.transactionId` identifies the
  exchange (either participant may create it) and `context.messageId` each
  request and its answer. `/on_reconcile` uses `CallbackAuthorizationHeader`,
  requires `settlementDate` and `settlementSummary`, and answers every
  settlement of the request. **Breaking.**
- Dispute codes are an enum; `SETTLEMENT_WINDOW_NOT_REACHED` and
  `AWAITING_INFORMATION` make a settlement pending, the others disputed.
  `Dispute` gains `field` and `referenceId`; `diffValue` is the answering
  participant's value minus the value it answers.
- The settlement object gains `orderDate` (Asia/Jakarta), `recoveryAmount`,
  `breakup[]` (codes include `PPN` and `PPH`; tax entries only explain the
  figures), `collections[]`, `settlementObligations[]`,
  `relatedSettlementId` and `adjustmentType`. `dueDate` may be stated in
  `/reconcile`. The payment fields and their rules are unchanged.
- `SettlementAccount` (`common/Payment/v1`): `holderRole` adds `SELLER`,
  `LOGISTICS`, `PROVIDER` and `OTHER`; `holderId`, `allocationFor` and
  `allocatedAmount` let the BPP split `netPayable` among its recipients. The
  BPP account rule accepts the BPP's own account or its split.
- `SettlementSummary` gains `settlementCount`, `pendingCount`, optional
  settlement-level counts, the agreed and unreconciled commission and
  netPayable totals (required in `/on_reconcile`), and optional
  `orderDayCounts`.

The older semantic-version entries below describe pre-release repository history;
they are not permanent published integer releases.

## v0.6.1 — May 2026

**Logistics patch — multi-stop P2P variant.**

This is a non-breaking additive patch to the logistics sector. No existing payloads, patterns, or schema packs are modified in a breaking way. All changes are additions.

### What changed

#### New variant: `flows/logistics/variants/multi-stop/v1/`

A new variant covering single-booking, single-rider (or single-AWB) deliveries that visit one pickup stop and two or more drop stops in declared sequence. Applies to `parcel` (with `routingTopology: P2P_MULTI_STOP`) and `hyperlocal`. Key fields introduced: `performanceAttributes.sequence`, `performanceAttributes.type` (PICKUP | DROP), `performanceAttributes.packageIds[]`, `performanceAttributes.verification`, `performanceAttributes.codAmount` per stop, `performanceAttributes.agentDetails` (pre-assigned rider), `performanceAttributes.executionLogs[]` (order log), consideration breakup type `MULTI_STOP_FEE`, and `breakup[].stopRef` for per-stop COD fees.

#### Modified: `flows/logistics/patterns/parcel/v1/pattern.yaml`

- `P2P_MULTI_STOP` added as a named `routingTopology` value in the phase 3 state machine description alongside the existing `P2P`, `P2H2P`, `P2H2H2P`.
- `multi-stop` added to `variantWindows` as the earliest-to-latest activation window (`init` through `on_status[DELIVERED]`).
- `MULTI_STOP_FEE` and `COD_FEE.stopRef` added to the `on_select` `conditionalFields` list.

#### Modified: `flows/logistics/patterns/hyperlocal/v1/pattern.yaml`

- `multi-stop` added to `variantWindows`.

#### New examples: `flows/logistics/patterns/parcel/v1/examples/`

- `init-multi-stop.json` — conformant `init` request for a three-stop P2P booking (Mumbai → Pune → Bengaluru) using ION schema URLs and `ion:` type prefixes.
- `on-confirm-multi-stop.json` — conformant `on_confirm` callback with AWB, pre-assigned agent, per-stop verification credentials (OTP/barcode), tracking URL, execution logs, and full tariff breakup including `MULTI_STOP_FEE` and per-stop `COD_FEE` lines.

#### Modified: `profile.json` in parcel and hyperlocal patterns

- `specVersion` bumped from `0.5.1-draft` to `0.6.1`.

---

## v0.6.0 — May 2026

**Initial published release.**

This is the first version of the ION Network Specification made available externally. It covers two active sectors — Trade and Logistics — and provides everything needed to build a conformant network participant.

---

### What is in this release

#### Protocol specification

The protocol specification and ION additions were maintained as separate
OpenAPI contracts:

- **`beckn.yaml`** — Beckn Protocol v2.0.0, vendored and pinned to `core-v2.0.0-rc1`. Defines 30 API endpoints and the core data model. Annotated with upgrade instructions. Do not edit.
- ION-only endpoints, network rules, and extension schemas were maintained in
  their dedicated API, policy, flow, and schema-pack artifacts.

#### Schema extension packs

27 attribute packs across three layers, each with `attributes.yaml`, `schema.json`, `context.jsonld`, `vocab.jsonld`, `profile.json`, `renderer.json`, `README.md`, `docs/`, and `examples/`.

**Core packs (L4) — 11 packs, apply to every sector:**

| Pack | Beckn attachment | What it covers |
|---|---|---|
| `core/address/v1` | Address | Indonesian address hierarchy: 34 BPS province codes, kabupaten, kelurahan, kecamatan, RT/RW, postal code, address type, landmark |
| `core/identity/v1` | Provider.providerAttributes | NPWP (16-digit), NIB (13-digit), NIK, PKP status, legal entity name, business type (PT/CV/UD/PERORANGAN) |
| `core/localization/v1` | Resource.resourceAttributes | LocalisedText pattern — name/shortDesc/longDesc as language-keyed objects (id, en, ms, zh, ar, ta, ko, ja) |
| `core/participant/v1` | Participant.participantAttributes | 20-role taxonomy, NPWP/NIB/NIK/KTP/passport, authorised signatory, full Indonesian address with RT/RW/patokan/accessibility |
| `core/payment/v1` | Settlement.settlementAttributes | PaymentDeclaration + QRIS, VirtualAccount, EWallet (16 providers), CashOnDelivery, BankTransfer, BISettlement (BI_FAST/RTGS/SKN), BNPL (12 providers), CardPayment, CreditTerms, Refund, InvoiceReference, ProcessingFee |
| `core/product/v1` | Resource.resourceAttributes | halalStatus (MUI/BPJPH), halalCertNumber, BPOM registration, SNI certification, SP-PIRT, ageRestricted, minAge |
| `core/raise/v1` | ION raise channel | ION issue tickets: type (11 values), priority, bilateral attempt log, evidence, thread, SLA, resolution |
| `core/rating/v1` | RatingInput.target.targetAttributes | Rating category (PROVIDER/ITEM/FULFILLMENT/AGENT), value 1–5, photo/video reviews, verified purchase, seller response |
| `core/reconcile/v1` | Settlement.settlementAttributes | reconId, settlement basis, amounts (base/finderFee/withholding), adjustments, tax withholdings (PPh22/PPh23/PPN), COD remittance batch, batch reconcile, clawbacks |
| `core/support/v1` | Support.channels[*] | Consumer complaint: category, complainant info, issue action trail (complainant + respondent), escalation levels (SELLER→BPSK→KOMINFO→ION) |
| `core/tax/v1` | Consideration.considerationAttributes.breakup[].taxDetail | Indonesia tax regime/category and e-Faktur reference; inherits rate, included, and taxableBase from RetailConsideration |

**Trade packs (L5) — 7 packs:**

| Pack | Beckn attachment | What it covers |
|---|---|---|
| `trade/commitment/v1` | Commitment.commitmentAttributes | lineId, resourceId, offerId, quantity, locked price, customisation selections, special instructions |
| `trade/consideration/v1` | Consideration.considerationAttributes | PPN/PPnBM rates, discount type/value, 31 breakup line types (ITEM, DELIVERY, TAX, COD_FEE, STREAMER_COMMISSION, PPH_WITHHOLDING, PAYMENT_MILESTONE, and more) |
| `trade/contract/v1` | Contract.contractAttributes | Fulfilment location, buyer instructions, invoice preferences (Faktur Pajak), credit terms, subscription billing, live commerce context, gifting details, payment schedule milestones, refund destination |
| `trade/offer/v1` | Offer.offerAttributes | 10 policy IRI fields, COD eligibility, return evidence requirements, flash sale mechanics, stock reservation, voucher stacking, payment method eligibility matrix, price change schedule |
| `trade/performance/v1` | Performance.performanceAttributes | performanceMode, SLA, agent identity, AWB, tracking URL, delivery OTP, proof of delivery, QC result, age verification at delivery, SLA breach tracking, shipping insurance |
| `trade/provider/v1` | Provider.providerAttributes | storeStatus, operating hours, holiday calendar, providerCategory (17 values), KYC lifecycle (status/level/validUntil/caveats), category licences, marketplace-managed logistics, live commerce |
| `trade/resource/v1` | Resource.resourceAttributes | resourceStructure (PLAIN/VARIANT/WITH_EXTRAS/COMPOSED/BUNDLE), resourceTangibility (PHYSICAL/DIGITAL_*), availability signal, variant matrix, customisation groups, category-specific sub-objects for food/fashion/electronics/beauty/agritech/pharmacy/packaged/regulatory, digital goods, image sets, videos, brand identity, geographic indication |

**Logistics packs (L5) — 10 packs:**

| Pack | Beckn attachment | What it covers |
|---|---|---|
| `logistics/commitment/v1` | Commitment.commitmentAttributes | Line identifiers, package count, weight/volume, container references, SKU manifest for warehouse |
| `logistics/consideration/v1` | Consideration.considerationAttributes | 63 breakup line types covering freight, surcharges, COD fees, customs duties, VAS fees, SLA rebates, tax lines |
| `logistics/contract/v1` | Contract.contractAttributes | FWA reference, invoice preferences (Faktur Pajak/Coretax), PPh23 withholding, PPN exemption, stamp duty, eKYC, cargo insurance (ICC A/B/C), customs declaration, INATRADE permits, LARTAS classification, fumigation/phytosanitary certificates |
| `logistics/offer/v1` | Offer.offerAttributes | Service level, transport mode, rate logic (11 types), zone/weight tiers, cut-off schedule (29 cut-off types), AWB allocation model, label formats, state timing commitments, COD fraud controls (OTP, denominations, daily limits, hold period, variance tolerance) |
| `logistics/participant-logistics/v1` | Participant.participantAttributes | PPJK customs-broker licence, driver SIM number and category (A/B_I/B_II/C/D) |
| `logistics/performance/v1` | Performance.performanceAttributes | AWB/BL/booking reference, pickup model and window, applied cut-offs, label bytes, multi-modal legs (pre-carriage/main/on-carriage), cold chain readings, RTS signal and routing, state timing history, sustainability report (GLEC carbon metrics) |
| `logistics/performance-states/v1` | (state machine definitions) | 10 state machine definitions: hyperlocal, parcel P2P/P2H2P/P2H2H2P, freight, warehouse, Ro-Ro, cross-border, reverse |
| `logistics/provider/v1` | Provider.providerAttributes | Catalog versioning, NIB/SIUP/ALFI/ASPERINDO, provider category (CARRIER_DIRECT/3PL/4PL/FORWARDER/AGGREGATOR/MARKETPLACE_LOGISTICS/WAREHOUSE_OPERATOR), patterns supported, modes, coverage, cold-chain/hazmat/high-value capability |
| `logistics/resource/v1` | Resource.resourceAttributes | Shipment object: weight/dimensions, declared value, hazmat (full IATA/IMDG/ADR dataset — class, UN number, packing group, PSN, NEM, segregation, ShippersDeclaration), lithium battery, temperature requirements, HS codes, commercial invoice, certificate of origin (9 preferential forms), packing list, vehicle-as-resource (Ro-Ro) |
| `logistics/tracking/v1` | Tracking.trackingAttributes | Tracking type (LIVE_GPS/AWB_URL/WEBHOOK/WEBSOCKET/POLLING_API), credentials, webhook events, current location, ETA, route polyline, agent details |

#### Transaction flows

**Trade — 12 patterns:**
storefront (reference), made-to-order (made-to-order), subscription (subscription), live-commerce (live/social commerce), digital-goods (digital goods), business-procurement (prepaid), business-procurement (business-credit variant), marketplace-inhouse, marketplace-listed, forward-auction, reverse-auction, XB (cross-border), B2G (government procurement).

**Trade — 6 variants:**
`during-transaction` (10 sub-variants), `cancellation` (4 sub-variants), `returns` (8 sub-variants), `rto` (4 sub-variants), `mid-transaction-changes` (7 sub-variants), `cross-cutting` (5 sub-variants: track, support, rating, reconcile, raise).

**Logistics — 6 patterns:**
hyperlocal, parcel (reference — all other patterns defined as deltas), freight, roro, cross-border (cross-border), warehouse.

**Logistics — 14 variants:**
`attempts`, `cancellation`, `cod`, `cold-chain`, `cross-cutting`, `customs`, `during-transaction`, `ekyc`, `exception`, `incident`, `reverse`, `rts-handoff`, `value-added`, `weight-dispute`.

#### Policy registry

16 categories, 79 ratified policy documents. Sellers declare policy intent as IRIs on offers; ION Central validates and enforces at every API boundary.

**Trade-originated categories:** RETURN (15), CANCELLATION (11), WARRANTY (8), DISPUTE (5), GRIEVANCE_SLA (4), PAYMENT_TERMS (8), PENALTY (19)

**Logistics-originated categories:** EVIDENCE (1), INSURANCE (1), SLA (1), RE_ATTEMPT (1), WEIGHT_DISPUTE (1), LIABILITY (2), INCIDENT (1), RTS_HANDOFF (1), LOGISTICS_FWA (2)

#### Error registry

10 category files, covering ION-1xxx (transport) through ION-9xxx (system). Machine-generated `registry.json` and `logistics-registry.json`. Every error entry is bilingual (id + en) and includes: `affected_field`, `affected_apis`, `schema_ref`, `flow_ref`, `resolution`.

#### Entity hierarchy model and worked examples

`docs/ION_Entity_Hierarchy_Model.md` — the onboarding classification system. Defines:

- **Three planes:** Business/Policy Compliance → Catalogue → Protocol/Technical Compliance
- **6 sectors:** Trade, Hospitality, Logistics, Mobility, Finance, Services
- **38 categories** with KBLI 2025 reference mapping
- **46 Catalogue Resource Categories (CRCs)** with status (ACTIVE/INACTIVE/GOVERNED) and GPC L0 crosswalk for Trade
- **CRC → attribute pack bridge** — each CRC maps to the schema sub-object it enforces, with a concrete before/after example (pharmacy medicine vs mineral water)
- **Patterns and variants** by sector — the transaction blueprint library
- **Path notation:** `sector / category-code / resource-category-code / pattern / variant`

`docs/ION_Resource_Categories.md` — complete CRC reference table. All 46 categories across 6 sectors with description, status, GPC crosswalk, and design notes explaining why categories are merged or kept separate.

`docs/ION_Bu_Sari_Wizard.md` — plain-language walkthrough of a pharmacy seller joining ION. Covers all hierarchy layers (Sector, Segment, CRC, Resource, Pattern, Variant, IGM, Reconciliation) through one seller's journey — the questions she answers, the screens she sees, and what ION derives automatically. Intended for business owners, product managers, regulators, and investors.

`docs/ION_Bu_Sari_Complete_Journey.md` — technical companion to the Wizard. Full API calls and JSON payloads for all 5 product listings, 3 transaction patterns, the IGM complaint flow, and financial reconciliation. Covers both `TRC-health-beauty` (pharmacy sub-object, delivery-time-kyc variant, subscription) and `TRC-food-bev` (food sub-object, allergens, nutrition facts, BPOM ML) in concrete detail.

#### Repository governance

- `beckn.yaml` — vendored with header explaining source, tag, last sync date, and 5-step upgrade process
- `GOVERNANCE.md` — ION Council, versioning policy (MAJOR.MINOR.PATCH-STAGE), 90-day upgrade notice period, extension conventions
- `LICENSE.md` — Apache-2.0
- `CODE_OF_CONDUCT.md` — Contributor Covenant v2.1
- `CONTRIBUTING.md` — contributor workflow, schema pack conventions, `$ref` discipline, naming rules, validation commands
- `docs/ION_Schema_Style_Guide.md` — authoritative pack-authoring guide

---

### Known limitations in this release

- **Production status:** Not live. v0.6.0 is a draft specification. Production launch date is set by ION Council.
- **Beckn upstream:** Targeting `core-v2.0.0-rc1`. ION will re-validate against final Beckn v2.0.0 and publish a corrected release if any wire-level changes are required.
- **Sectors:** Trade and Logistics are active. Hospitality, Mobility, Finance, and Services have reserved folder stubs — content will be published as their working groups ratify.
- **ONIX:** Reference implementation is in development. Available via ION DevLabs when ready.
- **KBLI migration:** KBLI 2020 → 2025 migration deadline is 18 June 2026 per Indonesian regulation. The entity hierarchy model references KBLI 2025 codes.

---

*ION Network — Indonesia Open Network. Built on Beckn Protocol v2.0.0.*
