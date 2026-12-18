# ION Trade — Release 2
## Consolidated business requirements and decision baseline

**Version:** 1.0 | **Date:** 12 December 2026 | **Status:** Business design baseline; technical implementation and validation pending

**Purpose.** Preserve the discussion and decisions that guide the next update of `ion-specs`. This is a business and specification-design reference for product owners, developers, reviewers and test authors. It is not a claim that the repository already implements the requirements.

**Source baseline.** `ION_Trade_Specs_Tracker.xlsx`, tab `03 Requirements` (50 requirement IDs); `ion-specs-main (6).zip` (current main snapshot); `ION_Trade_R2_Independent_Audit.xlsx` (prior independent assessment); and the subsequent A–H decision discussion. Later explicit decisions take precedence over earlier proposals and R3 deferrals for requirements in that tab. Decision IDs below are distinct from tracker IDs (e.g. decision C01 is not tracker C01).

## 1. Release scope and design intent

All 50 requirements in the Requirements tab are in R2 scope, including those formerly described as Not assessed, Needs example, Needs design or Built not merged. Existing Ready items must be preserved and regression-tested. Scope inclusion does not require every participant to implement every optional feature. R2 is the specification release, not a commitment that all participants will deploy all capabilities immediately.

The five primary implementation patterns are Storefront, Marketplace Listed, Marketplace In-house, Quick Commerce (QC), and Online Food Delivery (OFD). Dark stores and cloud kitchens are specialised fulfilment/business sub-patterns, not independent transaction protocols. Cloud kitchen as an OFD sub-pattern is the recommended documentation choice; the user explicitly agreed to support cloud kitchens and asked whether a distinct pattern would be better, but did not separately approve that classification. Other reference patterns already in the repository (Made-to-Order, Live Commerce, Digital Goods and Business Procurement) are not automatically promoted to implementation-ready status by this decision; preserve their existing material and assess separate scope explicitly.

### 1.1 Non-negotiable implementation principles

- Keep Storefront simple: a basic product, price, delivery option, payment and normal order lifecycle must not require advanced marketplace, kitchen or inventory features.
- Reuse existing Beckn v2 / ION schemas, extensions, APIs, CRCs and policy IRIs. Change schemas only where existing constructs cannot express the agreed behaviour. Preserve the core protocol and ONIX compatibility; avoid introducing a new API merely for convenience.
- Define shared behaviour once; specialise only for genuine business differences. Optional attributes must not become mandatory for basic transactions. Policies determine applicability and commercial terms; they do not replace structured transaction facts.
- Distinguish a supported capability from a mandatory participant capability, and a specification definition from demonstrated, validated, release-ready implementation.
- Maintain a single provider per network order. A Buyer App can aggregate multiple orders into one customer-facing checkout without combining providers in a single network order.
- Preserve existing privacy and data-minimisation controls; OTPs and preparation instructions require appropriate handling. Do not expand mandatory personal data merely to demonstrate a feature.
- R2 financial scope ends at mutually accepted reconciliation. SEAM facilitates movement of money afterwards; its availability is not an R2 prerequisite.
- Keep examples lean: reuse and extend existing fixtures, combine related requirements, and use small exception branches. No duplicated full journeys for every pattern.

### 1.2 Pattern applicability

| Capability | Basic Storefront | Marketplace Listed / In-house | Quick Commerce | OFD |
|---|---|---|---|---|
| Catalogue, quote, order, tracking, cancellation, support, ratings, reconciliation | Common, applicable lifecycle | Common | Common | Common |
| Variants, advanced seller promotions, optional fees | Optional | Optional | Optional | Optional; menu options where relevant |
| Pickup, delivery choices, multiple shipments, buyer-arranged logistics | Optional | Optional | Optional | Optional where meaningful |
| Inventory reservation | Optional | Optional | Optional | Optional where meaningful |
| Cost-plus | Optional seller permission | Optional seller permission | Optional seller permission | Optional seller permission |
| Returns, replacement, exchange | Policy-dependent | Policy-dependent | Policy-dependent | Refund/replacement; no routine physical returns/exchanges of prepared food |
| Substitution | Optional with buyer consent | Optional with buyer consent | Optional with buyer consent | Optional with buyer consent |
| Unilateral short-supply reduction | Not standard/allowed under the QC/OFD exception | Not standard/allowed under the QC/OFD exception | Restricted exception | Restricted exception |
| Dark store | Not required | May use ordinary location constructs | Supported sub-pattern | Not required |
| Menu choices, kitchen states, separate preparation/delivery estimates | Not applicable | Not applicable unless OFD offering | Not required | OFD-specific |
| Cloud kitchen | Not applicable | Not applicable unless OFD offering | Not applicable | Supported sub-pattern |

“Common” means the common specification governs the behaviour when applicable; this table does not itself set a new conformance mandate for every business model.

## 2. A — Catalogue, pricing and promotions

| Decision | Agreed requirement and rationale |
|---|---|
| A01 | Seller Apps alone publish network promotions; Seller Apps control eligibility, validity, applicability, redemption and stacking for those promotions. |
| A02 | Buyer App-funded promotions are independently managed in the Buyer App UI/commercial layer. Do not create Buyer App promotion publishing attributes in ION. |
| A03 | Seller and Buyer App promotions may apply simultaneously. The independent Buyer App discount must not reduce the network price or Seller App entitlement. |
| A04 | ION order value reflects Seller App-confirmed commercial terms, including seller discounts and network charges, not the customer's net payment after independent Buyer App discounts. |
| A05 | Buyer App proposes applicable published seller promotions and expected price; Seller App validates and confirms the final network quote. |
| A06 | Packaging, handling, platform, convenience, surge and voluntary tip charges are optional, identifiable price components when part of the network order. Independent Buyer App charges stay outside that order. |

Existing support for variants, catalogue publishing, discovery by text/category/location, price and tax breakup, standard delivery charges and markdowns must remain intact. R2 advanced promotion scope includes coupons, bundles, B1G1/B2G1, fixed/percentage and conditional discounts; distinguish immediate discounts from future cashback. Seller-side promotion funding may involve brands/merchants internally; network settlement remains BAP–BPP. Exact representation of seller-side funding and redemption is to be checked against existing schemas. The proposed classification principle is CRC for resource class and existing categorisation for detailed product taxonomy; confirm exact CRC governance in the technical review. These detailed subpoints were proposed in the discussion, not individually signed off.

**Financial illustration:** product Rp100,000 − seller promotion Rp10,000 + delivery Rp5,000 = ION order Rp95,000. Buyer App gives its own Rp15,000 discount; customer pays Rp80,000 and Buyer App funds Rp15,000. Seller entitlement is based on Rp95,000 subject to separately agreed fees. No Buyer App promotion field is required. Refunds must distinguish reversal of network value from actual customer payment.

## 3. B — Delivery and fulfilment

| Decision | Agreed requirement and rationale |
|---|---|
| B01 | Self pickup with pickup location/time and optional OTP verification. |
| B02 | Seller App names its own delivery options (standard, express, scheduled, etc.) and specifies price and promised time; no compulsory commercial service-name enum. |
| B03 | Seller can deliver directly or appoint external logistics, including providers not on ION. |
| B04 | An order may have multiple shipments, including units of one SKU split across shipments; explicit allocation of quantities is required. |
| B05 | Each shipment can have its own price, tracking and delivery timing, reconciled to the order total. |
| B06 | Delivery instructions can change after confirmation subject to fulfilment stage and seller acceptance. |
| B07 | Address changes require seller acceptance, serviceability and price revalidation. Obtain agreement before additional charges. |
| B08 | Buyer-arranged logistics supported where Seller App can hand over to the appointed provider. Responsibilities must be clear; no mandatory Logistics-sector integration. |
| B09 | Delivery and pickup can coexist in a single-provider order. |
| B10 | Seller can split an agreed shipment without additional customer charges. Retaining the promised delivery commitment was recommended; deterioration or extra charges should require buyer acceptance (confirm exact rule in technical review). |

Maintain quantity conservation across all fulfilments: allocated, delivered, cancelled, returned and remaining quantities must not double count the same units. Preserve order-level totals and identify each fulfilment and its related line quantities. The internal choice of fulfilment location belongs to the Seller App; expose only what is necessary for the agreed delivery, pickup or handover.

## 4. C — Quantity changes, short supply, substitution and cancellation

| Decision | Agreed requirement and rationale |
|---|---|
| C01 | Buyer can reduce confirmed quantities subject to policy and state. Increasing quantity requires a new order. Retain original order identity for reductions. |
| C02 | Seller-initiated reduction without fresh approval is restricted to QC/OFD, subject to applicable policy, no increased payable amount and independent fulfilment of remaining items. It is not standard Trade behaviour. |
| C03 | Product substitution is optional and requires buyer consent and corresponding Buyer/Seller App functionality. Seller proposes alternative, price and effect; buyer accepts/rejects. No silent substitution even at equal price. |
| C04 | Buyer-initiated quantity reduction recalculates promotion eligibility; seller-initiated short supply retains proportionate promotional benefit. Recompute applicable taxes, charges and refunds without arbitrary repricing. |
| C05 | Agreed API direction in principle: cancel/on_cancel for full order or whole line; update/on_update for partial quantity or other changes; seller-originated on_update for short supply. Exact mapping must be validated against Beckn/ION. |
| C06 | Cancellation preview is a valid R2 use case: obtain eligibility, fees, promotion effect, revised total and expected refund without modifying the order. Technical mechanism remains open; reuse existing APIs if feasible. |

Partial fulfilment preference at checkout and pre-authorised substitution were discussed as optional proposals, not explicitly approved in their own right. Do not treat pre-authorisation as a waiver of the explicit consent rule without further design confirmation. Higher-priced substitution needs additional payment and explicit consent; lower-priced substitution requires appropriate refund. If substitution is rejected, cancel the affected item or offer another permitted option. Outside QC/OFD, no unilateral short-supply exception is authorised by this discussion; use mutual agreement or the applicable cancellation process.

**Promotion example:** 3 units × Rp50,000, Rp30,000 promotion, original payable Rp120,000. Buyer reduces to 2: eligibility lost, revised Rp100,000, refund Rp20,000. Seller reduces to 2: allocated benefit Rp20,000 retained, revised Rp80,000, refund Rp40,000. No extra charges in this illustration. For free-item and mixed bundles, allocate benefit deterministically at confirmation rather than blindly divide by item count. Exact allocation/rounding and mixed-responsibility handling remain technical design tasks.

## 5. D — Failed delivery, RTO, returns, replacement and exchange

All D01–D10 were explicitly approved.

| Decision | Agreed requirement |
|---|---|
| D01 | Temporary failure, reason, reattempt/reschedule, final failure, return to origin (RTO) and completion; failure does not automatically cancel the order. |
| D02 | RTO charges and refund timing depend on cause and policy. Buyer unavailable/refusal may incur agreed charges; seller error or transit damage should not impose extra buyer costs. Logistics liability follows the relevant arrangements. |
| D03 | Normal eligible return is an order-lifecycle event; grievance is for contested or unresolved issues. Use support/on_support for complaints; escalate unresolved disputes to SATU under applicable processes. |
| D04 | Full order, individual line and partial quantity returns supported. |
| D05 | Same-product replacement as a linked fulfilment within original order, where the commercial contract remains unchanged; avoid duplicate sale/settlement. |
| D06 | Exchange for a different product/variant as a linked return and new commercial transaction; support higher/lower/equal price outcomes. Do not overwrite original purchased SKU after delivery. |
| D07 | Refund without physical return allowed under policy or agreed grievance remedy. |
| D08 | Return pickup and customer drop-off supported. |
| D09 | Inspection/acceptance/rejection optional according to policy; refund may precede or follow inspection when permitted. |
| D10 | Return logistics charges depend on reason and applicable policy. Zero-cost replacement supported where applicable. |

**Lifecycle:** unsuccessful delivery may lead to reattempt or RTO and a financial outcome; delivered goods may lead to normal return, replacement or exchange, or a grievance where needed. Preserve links to original order/line/quantity, fulfilment and financial adjustments. A refund without physical return does not imply a reverse shipment. Return, refund and grievance states must remain distinguishable. Prepared food generally uses refund/replacement rather than routine physical return.

## 6. E — Payment, commission, refunds and reconciliation

| Decision | Agreed requirement |
|---|---|
| E01 | Four collection models: prepaid collected by Buyer App or Seller App; COD collected by either participant or appointed agent. Establish collector before confirmation. Capability support does not establish legal or commercial authorisation. |
| E02 | Two commercial models: seller-declared cost-plus permission and all-inclusive pricing. Independent Buyer App markup is outside network order value and Seller App invoice; all-inclusive inter-participant commission uses buyer finder fee. Internal marketplace fees remain outside ION. |
| E03 | Both settlement directions supported. Either party can initiate reconciliation. API names are role-specific, not an initiation sequence. |
| E04 | Final finder fee adjustment can be mutually agreed during reconciliation; no compulsory proportional adjustment. Preserve original fee basis and financial events; no unilateral changes. |
| E05 | Successful/authorised payment for prepaid precedes confirm; accepted on_confirm must be ACKed by BAP for confirmation exchange to be considered complete. |
| E06 | Explicit payment and confirmation recovery, retries, status recovery and duplicate prevention must be documented. |
| E07 | Item-level, quantity-level and amount-based partial refunds; preserve reason, amount, reference and execution status. |
| E08 | Original payment collector initiates refund through its payment arrangements; other participant can request/agree but must not duplicate execution. |
| E09 | Subsequent refund/remedy after accepted settlement is reflected as an adjustment in later reconciliation; do not rewrite accepted records. |
| E10 | R2 ends at reconciliation; SEAM handles subsequent movement of money. Internal payouts to brands/merchants/outlets/logistics are outside network reconciliation. |
| E11 | Buyer App promotion/markup customer-facing refund calculation remains outside network commercial value. |

### 6.1 Commercial models

| Illustration (excluding tax and other charges) | Cost-plus | All-inclusive |
|---|---:|---:|
| Seller listed / network order value | Rp100,000 | Rp100,000 |
| Independent Buyer App markup | Rp10,000 | — |
| Included buyer finder fee | — | Rp10,000 |
| Customer-facing price | Rp110,000 | Rp100,000 |
| Seller entitlement | Rp100,000 | Rp90,000 |
| Buyer App earnings | Rp10,000 | Rp10,000 |

Seller App must explicitly permit cost-plus through a flag or equivalent existing construct. Exact placement (provider, offering or other appropriate level), inheritance, default behaviour and how model is fixed at checkout are technical design decisions. All-inclusive default and no hybrid cost-plus/finder-fee model were recommended, not separately approved. Buyer App manages its own markup disclosure and invoicing; being outside the seller invoice does not remove legal/tax obligations. For seller-collected payment in cost-plus or Buyer App-funded promotion cases, the independent customer-facing amounts must not be confused with the seller's collection obligation; the collection/refund split requires technical design or commercial arrangements without silently changing ION value.

### 6.2 Confirmation and recovery

1. Seller confirms final quote; prepaid payment succeeds or is authorised according to the collection model.
2. BAP sends `confirm`; BPP sends protocol ACK (not a commercial acceptance).
3. BPP sends `on_confirm` with accepted or rejected outcome. BAP ACKs the callback.
4. ION confirmation completion requires an accepted `on_confirm` acknowledged by BAP. A rejected callback does not create a confirmed order merely because it is ACKed.
5. Where payment succeeds but seller rejects, initiate refund/reversal. Where confirm or callback is lost, recover the existing order and safely retry instead of creating another order/payment. If BAP's ACK is lost, BPP retries/reconciles state without duplicating business actions. ACK alone is not a new commercial acceptance mechanism.

Payment failure must not be represented as paid; refund initiation and refund completion are distinct from order status. The exact safe state transition and timeout recovery rules must be tested, including manual restaurant acceptance.

### 6.3 Reconciliation and financial integrity

Use existing two-party BAP–BPP reconciliation: BAP sends `reconcile`, BPP sends `on_reconcile`, whichever party initiates. Initiator proposes, counterparty agrees or disputes, and proposer completes mutual agreement in accordance with existing reconciliation design. No unilateral net settlement. Existing order/date/transaction correlation, accord handling and mutually accepted record rules must be preserved and verified against the current common specification.

Example: network order Rp100,000, finder fee Rp5,000. If BAP collects, BAP owes BPP Rp95,000; if BPP collects, BPP owes BAP Rp5,000. After accepted settlement, customer refund Rp30,000 and mutually agreed fee reduction to Rp3,500 produces Rp28,500 adjustment from BPP to BAP in the first collection model. This is illustrative, not a mandated fee policy.

For the A04 example, full cancellation reverses Rp95,000 network value subject to applicable charges, while actual customer refund is independently computed by BAP against Rp80,000 customer payment and its own promotion. Avoid treating network reversal as customer cash refund. Record financial events consistently and avoid duplicate refunds/settlements.

## 7. F — Common protocol behaviour and compatibility

| Decision | Agreed requirement |
|---|---|
| F01 | Safe retries of same logical request, duplicate requests/callbacks without repeated business actions, conflict rejection for same identity with different content, new message identity for new business action. Recover missing callbacks. |
| F02 | Distinguish retryable technical errors, permanent validation errors, business rejection and state conflict. Reuse existing error catalogue before adding codes. |
| F03 | Validate delayed/out-of-order events at the relevant object level (order, fulfilment, return, payment, grievance); do not regress completed states. Timestamp alone is insufficient. |
| F04 | Formal BAP/BPP capability discovery using ONIX participant profiles deferred. R2 documents optional behaviour and establishes mutual support through integration/testing. No new ONIX dependency. |
| F05 | Unsupported optional feature: mutually supported fallback or explicit rejection; no silent change in commercial terms or loss of information. |
| F06 | Basic R2 participants interoperate with advanced participants on mutually supported capabilities; preserve R1 behaviour where feasible and document incompatibilities. |

For C36, the R2 deliverable is explicit optionality, default-not-assumed behaviour and fallback documentation; formal machine-readable profile negotiation is an explicitly deferred subcomponent, not silently marked implemented. Future profile enhancement may cover supported versions, patterns and capability versions. Verify existing message/transaction ID correlation and security rules before defining retries; do not alter protocol semantics casually.

## 8. G — Marketplace and Quick Commerce

| Decision | Agreed requirement |
|---|---|
| G01 | Listed and In-house are business patterns using common schemas/APIs. Seller App remains responsible towards Buyer App. |
| G02 | MAP-TITAN catalogue construct: multiple providers, independent catalogue(s), inventory, locations, operating hours, promotions, fulfilment and policies. |
| G03 | Separate network orders per distinct provider only. A single customer checkout/payment experience may aggregate them in the Buyer App, but no combined multi-provider network order. |
| G04 | Internal merchant/brand settlement outside ION; BAP–BPP reconciliation remains at participant level. |
| G05 | Both cost-plus and all-inclusive models available in marketplace patterns. |
| G06 | QC reuses Storefront with rapid stock changes, location-specific serviceability, immediate fulfilment, stock validation, restricted short supply and consent-based substitution. No mandatory speed tiers. |
| G07 | Temporary inventory reservation optional; communicate validity where supported. Revalidate availability before confirmation; use payment recovery on failure. |
| G08 | Dark stores supported as fulfilment locations, not a separate mandatory provider type. Retail stores, warehouses and distribution centres can use same construct. |

| Aspect | Listed | In-house |
|---|---|---|
| Provider | Independent merchant or brand | Marketplace-operated provider/brand/outlet |
| Catalogue and inventory | Merchant-managed or marketplace-assisted | Marketplace-managed or underlying systems |
| Pricing | Merchant-defined/commercially agreed | Marketplace-controlled |
| Fulfilment | Merchant or marketplace arranged | Marketplace or appointed provider |
| Network obligations | Seller App | Seller App |

Dark stores may have separate stock, hours, service areas and delivery commitments; delivery-only locations must not falsely advertise pickup. Seller dynamically selects suitable location; location-specific reservation where supported. A provider may have a common product catalogue across locations. Distinct brands may be included in one order only when they are genuinely under one provider; this does not relax G03.

## 9. H — Online Food Delivery

H01–H12 were treated as accepted in the discussion because the user's response focused on H13–H16. This is an inferred approval, not an explicit item-by-item confirmation. H13–H16 have explicit user feedback.

| Decision | Requirement |
|---|---|
| H01 | Move restaurant ordering/OFD to Trade; restaurant reservations and dine-in experiences remain Hospitality. Packaged retail ordinarily uses Storefront. |
| H02 | Menu size variants, required choices, optional extras, paid modifiers and min/max selection constraints. |
| H03 | Fixed and customisable combos with component-level choices. |
| H04 | Outlet-specific menu, stock, hours and serviceability. |
| H05 | Temporary outlet closure, sold-out items and unavailable modifiers; communicate refusal where relevant. |
| H06 | Prepared food and packaged retail products from the same provider in one order. |
| H07 | Automatic/manual restaurant acceptance, with coherent payment and rejection handling. |
| H08 | Accepted, preparing, ready, handover, delivery and delay states; only OFD needs kitchen-specific states. |
| H09 | Cancellation eligibility, charges and refunds according to preparation stage and policy. |
| H10 | Optional OTP for delivery/pickup verification; include failed handover outcome. |
| H11 | Existing support/on_support for missing, incorrect, damaged or unsatisfactory food. |
| H12 | Partial/full refund or replacement; no routine physical return/exchange for prepared food. |
| H13 | Shared kitchen locations for multiple virtual or restaurant brands; each provider has its own menu/price/policies. Separate orders per provider. Recommended as OFD sub-pattern. |
| H14 | Immediate and scheduled orders, using existing fulfilment timing where possible. |
| H15 | Separate preparation and delivery estimates specifically for OFD; support delay updates. Do not require these in Storefront. |
| H16 | Optional customer preparation instructions (e.g. no onions); not guaranteed modifications or allergen assurances. Structured options for priced/mandatory customisation. |

Illustrative timing: acceptance → preparation (15 minutes) → ready for pickup → delivery (15 minutes) → delivered. These are illustrative estimates, not universal commitments. When a Buyer App arranges delivery, the preparation-ready estimate supports handover coordination. Cloud kitchen sharing must not merge providers or require customers to understand the internal kitchen allocation.

## 10. Technical decisions still to close

These are not grounds to defer the corresponding business requirements; they are the design tasks for the next implementation stage.

| Topic | Required resolution |
|---|---|
| Existing source | Obtain and inspect unmerged OFD branch / B03 candidate / referenced PRs #66–71 before duplicating work. Main snapshot alone cannot verify that branch. |
| Promotion details | Verify existing funding/stacking/redemption constructs, seller-side funding semantics, cashback scope, deterministic allocation and currency rounding; confirm detailed taxonomy/CRC governance. |
| Cost-plus | Decide exact permission field/level, inheritance, default, hybrid prohibition, confirmed-order representation and seller-collected payment edge cases. |
| Cancellation/return | Validate API mapping and non-mutating preview; model links, quantities, charges, states and exchange commercial transaction. |
| Short supply | Define eligibility evidence, checkout partial-fulfilment preference (if adopted), pre-authorised substitution (if adopted), consent mechanism, timing and explicit unsupported outcomes. |
| Delivery | Clarify post-confirmation delivery commitment change rule and buyer-arranged handover responsibility. |
| Confirmation | Specify lost ACK/callback, retry identities, reconciliation of divergent states, payment reversal and deduplication. |
| OFD classification | Align sector registry/CRC/policy applicability, examples, schema references and documentation; avoid breaking Hospitality reservation flows. Confirm cloud kitchen documentation level and inferred H01–H12 approvals. |
| Capability awareness | R2 documentation and fallback only; ONIX profile discovery deferred. |
| Compatibility | Identify additive vs breaking changes; test minimal Storefront and R1 compatibility where feasible. |

## 11. Minimum example and validation plan

The following are logical coverage packages, not mandatory new full journeys. Reuse existing valid examples wherever possible; merge packages if one coherent example covers several, and add small negative fixtures where necessary.

| Package | Coverage / approach |
|---|---|
| E01 | Catalogue, availability, variants, serviceability and promotion — extend existing catalogue. |
| E02 | Quote, delivery choices, fees, coupons, stacking and pricing models — extend existing checkout; keep a basic example untouched. |
| E03 | Pickup with optional verification — short variation. |
| E04 | COD collection directions and finder fee — small variants of existing payment/reconciliation examples. |
| E05 | Split shipments and quantities, buyer reduction, QC/OFD short supply — common journey with applicable branches. |
| E06 | Failed delivery, reattempt, RTO and financial outcome — one branched journey. |
| E07 | Return, partial return, replacement, linked exchange and refund without return — common journey plus short branches. |
| E08 | Marketplace Listed, provider obligations and commission — representative transaction. |
| E09 | Marketplace In-house, multi-brand catalogue and separate provider orders — representative transaction, not combined order. |
| E10 | QC dark store, optional reservation and stock change — Storefront variation. |
| E11 | OFD menu to delivery/pickup; cloud kitchen and scheduling where useful — reuse unmerged candidate if suitable. |
| E12 | OFD rejection, preparation cancellation, failed handover and missing-item remedy — focused branches. |
| E13 | Payment failure, lost confirmation/ACK, duplicate and out-of-order event — focused protocol fixtures. |
| E14 | Optional feature fallback/rejection — minimal fixtures; no ONIX profile implementation. |

Validation must include schema and extension validation, Beckn/ION context and correlation, CRC and policy IRI resolution, legal state transitions, quantity and monetary conservation, promotion/refund calculations, mutual reconciliation acceptance, negative scenarios, and regression of existing examples. Full validation includes runtime/ONIX and OPA checks where required; offline checks alone are insufficient. Earlier audit reported passing local tests but could not finish full validation due to absent Git history and OPA in its environment. Do not mark a requirement Ready solely on that basis.

## 12. Requirements traceability — all 50 tracker rows

The following mapping reproduces the requirement names from the tracker and links them to the business decisions above. It is a planning trace, not an implementation status update. Existing Ready rows remain subject to regression checks.

| Tracker ID | Requirement | Decision reference |
|---|---|---|
| C01 | Seller publishes catalogue | A; G02 |
| C02 | Size, colour and other variants | A; H02 |
| C03 | Stock, opening hours, serviceable areas | A; G06–G08; H04–H05 |
| C04 | Search by text, category, location | A; F06 |
| C05 | Price and tax breakup | A04–A06; E02 |
| C06 | Delivery charge | B02; B05 |
| C07 | Packaging, platform and other fees | A06; E02 |
| C08 | Discounts and price markdowns | A01–A05 |
| C09 | Coupons and bundle offers | A01–A05 |
| C10 | Quote before checkout | A05; E02; E05 |
| C11 | Home delivery | B02–B03 |
| C12 | Self pickup | B01; B09 |
| C13 | Delivery speed options | B02–B03; B08 |
| C14 | Checkout and prepaid payment | E01; E05–E06 |
| C15 | Cash on delivery | E01; E03 |
| C16 | Order confirmation | E05–E06; F01 |
| C17 | Status updates and tracking | B05; F03; H08 |
| C18 | Different items in separate shipments | B04–B05; B10 |
| C19 | Units of one item split across shipments | B04–B05 |
| C20 | Change delivery instructions | B06–B07 |
| C21 | Buyer changes quantity | C01; C04–C06 |
| C22 | Seller cannot supply all units | C02–C04; G06 |
| C23 | Failed delivery | D01–D02 |
| C24 | Buyer cancels order | C05–C06 |
| C25 | Buyer cancels some items | C01; C05–C06 |
| C26 | Seller cancels | C02; C05; E05 |
| C27 | Refund after cancellation | E07–E09; C06 |
| C28 | Return and refund | D03–D04; D07–D10 |
| C29 | Exchange or replacement | D05–D06 |
| C30 | Support and grievance | D03; H11 |
| C31 | Ratings | Existing ratings regression |
| C32 | Settlement and reconciliation | E03–E04; E09–E10 |
| C33 | Buyer app fee on prepaid orders | E02–E04 |
| C34 | Buyer app fee on cash on delivery | E01–E04 |
| C35 | Error handling, correlation, idempotency | F01–F03 |
| C36 | Optional feature declaration, default off and fallback | F04–F06 |
| C37 | Payment failure, retry and confirmation recovery | E05–E06; F01 |
| C38 | Advanced promotion funding, stacking and redemption | A01–A05; C04 |
| C39 | Partial refund and remedy financial integrity | E07–E11; D07 |
| C40 | Product category and resource classification | A; H01; G02 |
| SF-01 | Standard retail lifecycle, including return-to-origin and returns | B; C; D |
| ML-01 | Provider ownership, listed offers, seller obligations and BPP routing; no duplicate checkout model | G01–G05; E02 |
| MI-01 | Brand/provider catalogue boundaries, fulfillment ownership and settlement allocation | G01–G05 |
| QC-01 | Rapid stock changes, serviceability, immediate fulfillment; speed tiers not assumed | G06–G08; C02 |
| OFD-01 | Size variants, required choices, paid extras, selectable meals and packaged goods in one order | H02–H03; H06; H16 |
| OFD-02 | Closed outlet, sold-out item, unavailable option, outlet-specific menu, serviceable area and refusal | H04–H05; H13 |
| OFD-03 | Accept, reject, preparing, ready, delay and consistent payment effects | H07–H08; H14–H15; E05 |
| OFD-04 | Policy-based eligibility before and after preparation; fee and refund | H09; C06; E07 |
| OFD-05 | Delivery with verification, immediate pickup, failed handover | H10; B01; D01 |
| OFD-06 | Missing/incorrect food, partial refund and replacement decision; no routine physical return | H11–H12; D07; E07 |

## 13. Implementation handoff and acceptance

1. Freeze this business baseline and record any subsequent clarifications in a change register.
2. Inspect main and the unmerged OFD source; map every tracker row to existing schema, policy, flow, documentation and example evidence.
3. Identify the smallest necessary changes, keeping a basic Storefront path and avoiding unnecessary API/ONIX changes.
4. Implement in a separate candidate; preserve existing unrelated patterns and common specifications.
5. Add or extend only the minimum examples needed; run positive and negative conformance, financial and regression checks.
6. Produce a change register, validation report and updated tracker with actual evidence and explicit limitations.

**Release acceptance:** all 50 rows accounted for, applicable behaviour defined and demonstrated, optionality explicit, relevant tests passing, unresolved technical issues disclosed, and no unsupported claim that the release or unmerged work is complete. Formal ONIX capability discovery and post-reconciliation movement of money are outside the R2 implementation boundary.
