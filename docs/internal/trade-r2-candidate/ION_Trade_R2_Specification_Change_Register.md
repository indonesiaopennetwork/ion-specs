# ION Trade R2 — Specification change register
**Version:** 0.1 — proposed implementation plan | **Date:** 12 December 2026

## 1. Control and scope
Inputs: `ion-specs-main (6).zip`, `ION_Trade_Specs_Tracker.xlsx`, `ION_Trade_R2_Requirements_and_Decision_Baseline.md`. Current main snapshot extracted and inspected; no repo modifications made. The separate OFD branch/PRs #66–71/B03 candidate were not supplied. All entries are planned changes, not completed implementation. File names for new artifacts and proposed fields are provisional. R2 includes all 50 tracker requirements, subject to the agreed ONIX discovery deferral; R2 ends at reconciliation. Preserve unrelated sectors and existing reference patterns. Do not amend vendored upstream Beckn schemas. Do not amend published R1.

**Classification:** Retain = no semantic edit expected; Modify = existing source needs change; Assess = change only if reuse is insufficient; Add = new artifact proposed; Regenerate = derived output, not manually authored. Breaking IDs refer to section 4. A new optional field may still be incompatible with strict clients. No schema diff or runtime compatibility test is claimed at this planning stage.

## 2. Object-level register
Existing property names below were checked against the R2 schema JSON definitions; proposed fields are deliberately not named as if already present. Requirement IDs refer to tracker rows, not meeting decision IDs.

| ID | Requirements | Object / pack | Current object and proposed delta | Normative design / acceptance | Compatibility | Example |
|---|---|---|---|---|---|---|
| O01 | C01 C03 MI-01 ML-01 QC-01 OFD-02 | TradeProvider | Modify if needed: providerLocations, operatingHours, closures, serviceabilityByCategory | Reuse location IDs; optional dark-store/cloud-kitchen role, location inventory linkage; shared kitchen across providers does not merge contracts. | Additive / conditional | E01 E10 E11 |
| O02 | C02 C03 C04 C40 OFD-01 OFD-02 | TradeResource | Retain variantFamilyId, variantGroups, variantValues, discoveryHints; extend availability only if needed; revise crc guidance and categorisation | Location-specific stock and modifiers; distinguish CRC from taxonomy; prepared meals Trade; no new category per pattern. | B01 / B06 | E01 E10 E11 |
| O03 | C08 C09 C38 C21 C22 C39 | TradeOffer | Retain mechanics, stackingGroup, stackingRules, subsidyBreakup, reservationWindowSeconds; clarify seller-only publication and promotion allocation | Buyer-funded UI discounts excluded; BAP proposes BPP validates; persist allocation basis for refunds; buyer reduction recalculates, seller short supply preserves allocated benefit; check cashback semantics. | B05 | E01 E02 E05 |
| O04 | C05 C10 C33 C34 ML-01 | TradeOffer | Add optional commercial pricing permission (name TBD); retain priceModel FIXED/DYNAMIC/TIERED | Default all-inclusive proposed; cost-plus explicitly permitted; decide provider inheritance and hybrid prohibition; freeze selected model in quote/contract. | B02 | E02 E08 |
| O05 | C03 C06 C12 C13 QC-01 OFD-05 | TradeOffer | Retain policies, timeToShip, selfPickupOtp, selfPickupInstructions, reservationWindowSeconds; check delivery choice structure | Seller-defined service names, price and timing; optional inventory hold with expiry; OTP conditional and not published as actual customer secret. | Additive / conditional | E02 E03 E10 |
| O06 | C02 OFD-01 OFD-06 | TradeCommitment | Retain selectedCustomizations, addOnIds, specialInstructions, replacementPreferred; extend only if selection links insufficient | Structured paid/mandatory choices; free text not guaranteed or allergen assurance; preserve original line identity. | Additive / conditional | E11 E12 |
| O07 | C18 C19 C21 C22 C25 C28 C29 | TradeCommitment | Assess quantity allocation, originalPrice and price; add explicit allocation/reference only if Beckn links insufficient | Conserve ordered, shipped, cancelled, returned and replaced quantities; no duplicate refunds; no quantity increase; same-SKU split supported. | B04 | E05 E07 |
| O08 | C11 C12 C13 C17 C18 C19 C20 C23 C28 C29 QC-01 OFD-03 OFD-05 | TradePerformance | Retain fulfillingLocationId, performanceMode, trackingNumber, trackingUrl, estimatedDeliveryTime, logisticsProviderId, returnQcDetails; extend responsibility/linkage if missing | Buyer or seller arranged logistics; mixed pickup/delivery; per-shipment timing and charges; optional OTP; original promised delivery retained unless accepted change; reverse/replacement link; OFD prep estimate only in OFD profile. | B04 B06 | E03 E05 E06 E07 E11 |
| O09 | C17 C23 C28 C29 OFD-03 OFD-04 OFD-05 SF-01 | TradePerformanceStates | Modify states.yaml: reuse standard, self_pickup, return, replacement, rto, exchange_variant and mto codes; fill missing transitions; OFD-specific branch | Do not repurpose existing status codes; add failure/reattempt, return inspection and OFD delay as needed; per-performance transitions; do not complete entire contract on first shipment. | B04 B06 | E05 E06 E07 E11 E12 |
| O10 | C10 C16 C20 C21 C22 C24 C25 C26 C28 C29 C33 C35 C36 C37 ML-01 MI-01 | TradeContract | Retain quoteReference, deliveryPreferences, cancellation, parentContractId; assess confirmed commercial model, change proposal/consent and return linkage | Use existing context.try preview; distinguish full/line cancel from quantity update; seller short supply only QC/OFD; substitution consent; one provider per order; exchange linked new contract. | B03 B04 B07 | E05 E07 E08 E09 E13 E14 |
| O11 | C05 C06 C07 C08 C09 C18 C19 C21 C22 C27 C33 C34 C38 C39 | TradeConsideration | Modify/clarify breakup, buyerFinderFee, deliveryFee; assess optional fee codes and allocation refs | Packaging/handling/platform/convenience/surge/tips optional; separate seller fee vs finder fee vs off-network markup; no duplicate commission; currency rounding and allocation. | B02 B05 B06 | E02 E04 E05 E08 |
| O12 | C14 C15 C16 C27 C33 C34 C37 C39 | Payment | Retain IONPayment.collectedBy, timing, status, amount, gatewayRef, methodDetail, refund, settlementAccounts; assess Refund reference/status for multiple partial events | Four collection models; network value separate from customer tender; original collector executes refund; safe reversal/retry; seller-collected cost-plus unresolved. | B02 B03 B05 | E04 E12 E13 |
| O13 | C27 C32 C33 C34 C39 | Settlement | Retain IONSettlementReconciliation orderAmount, commission, breakup, collections, settlementObligations, relatedSettlementId, adjustmentType, accord; verify constraints | Either initiates; BAP reconcile/BPP on_reconcile; bilateral final acceptance; finder fee adjustment agreed there; signed direction, no reopening accepted record; later adjustment. | B02 B05 | E04 E07 E08 |
| O14 | C27 C32 C39 | TradeSettlement | Review refund, adjustments, reconciliationId, reconciliationStatus; retain unless duplication or semantic conflict with common Payment/Settlement | Do not create parallel settlement source of truth; clarify attachment/use, not actual fund movement. | B05 if changed | E07 |
| O15 | C30 C39 OFD-06 | Grievance | Retain affected, resolution, decision, execution, FinancialEffect, RemedyAction; verify item/quantity/amount remedies | Normal return outside grievance; disputed return and food complaint use support; counterparty agreement per existing authorization; dedup refund execution. | Retain / conditional | E07 E12 |
| O16 | C01 C14 C32 ML-01 MI-01 | TradeParticipant | Retain role/person/organization/billingAddress; check provider, BAP and BPP identity references | No new participant role for dark store/cloud kitchen; no merchant-level network settlement. | Retain | E08 E09 |
| O17 | C16 C24 C25 C35 C36 C37 | Core API | Retain context.try, transaction_id/message_id and ACK envelope; document completion, correlation, errors and recovery | Accepted on_confirm plus BAP ACK; lost ACK/callback recovery without double execution; state-level dedup; no new API or ONIX capability registry. | B03 B07 | E13 E14 |
| O18 | C31 | Core ratings | Retain rate/on_rate and regression fixture | No ratings redesign. | Retain | Existing rate.json/on_rate.json |
| O19 | C20 C23 C28 C40 | Common location/address/tax/registration | Retain IdentifiableLocation, Address, Tax, BusinessRegistration, IONParticipant and ParticipantExtension | Reuse existing address/location, taxes, identities; no new required PII or common schema change without evidence. | Retain | Existing regression |
| O20 | OFD-01 OFD-02 OFD-03 OFD-04 OFD-05 OFD-06 | OFD profile | Add pattern; reuse TradeProvider/Resource/Offer/Commitment/Performance food/preparation fields; new extension only after branch comparison | Manual/auto accept, kitchen states, scheduling, distinct preparation vs delivery, cloud kitchen sub-pattern, cancellation policy and remedies. | B01 B06 | E11 E12 |
| O21 | C36 QC-01 SF-01 | Pattern applicability | Modify docs/profiles; add QC profile; optional features default unavailable unless mutually agreed during integration | No formal ONIX discovery; safe fallback/reject; minimal Storefront must remain valid. | B06 | E10 E14 |

## 3. File-level register
Paths are relative to repository root. Brace-free lists of companion filenames mean individual files within the stated directory; all existing paths were checked. Generated outputs are conditional on source changes.

| ID | Path | Action | Object IDs | Change / gate |
|---|---|---|---|---|
| F001 | `releases/release2/schema/extension/trade/TradeProvider/v1/attributes.yaml` | Modify / assess | O01 O20 | Author only necessary changes; verify inherited fields before adding. |
| F002 | `releases/release2/schema/extension/trade/TradeProvider/v1/schema.json` | Regenerate / assess | O01 O20 | Synchronize schema pack and metadata only where affected; preserve IRI and attachment semantics. |
| F003 | `releases/release2/schema/extension/trade/TradeProvider/v1/context.jsonld` | Regenerate / assess | O01 O20 | Synchronize schema pack and metadata only where affected; preserve IRI and attachment semantics. |
| F004 | `releases/release2/schema/extension/trade/TradeProvider/v1/vocab.jsonld` | Regenerate / assess | O01 O20 | Synchronize schema pack and metadata only where affected; preserve IRI and attachment semantics. |
| F005 | `releases/release2/schema/extension/trade/TradeProvider/v1/renderer.json` | Regenerate / assess | O01 O20 | Synchronize schema pack and metadata only where affected; preserve IRI and attachment semantics. |
| F006 | `releases/release2/schema/extension/trade/TradeProvider/v1/profile.json` | Regenerate / assess | O01 O20 | Synchronize schema pack and metadata only where affected; preserve IRI and attachment semantics. |
| F007 | `releases/release2/schema/extension/trade/TradeProvider/v1/README.md` | Modify / assess | O01 O20 | Explain optionality and examples; no Storefront complexity. |
| F008 | `releases/release2/schema/extension/trade/TradeResource/v1/attributes.yaml` | Modify / assess | O02 O20 | Author only necessary changes; verify inherited fields before adding. |
| F009 | `releases/release2/schema/extension/trade/TradeResource/v1/schema.json` | Regenerate / assess | O02 O20 | Synchronize schema pack and metadata only where affected; preserve IRI and attachment semantics. |
| F010 | `releases/release2/schema/extension/trade/TradeResource/v1/context.jsonld` | Regenerate / assess | O02 O20 | Synchronize schema pack and metadata only where affected; preserve IRI and attachment semantics. |
| F011 | `releases/release2/schema/extension/trade/TradeResource/v1/vocab.jsonld` | Regenerate / assess | O02 O20 | Synchronize schema pack and metadata only where affected; preserve IRI and attachment semantics. |
| F012 | `releases/release2/schema/extension/trade/TradeResource/v1/renderer.json` | Regenerate / assess | O02 O20 | Synchronize schema pack and metadata only where affected; preserve IRI and attachment semantics. |
| F013 | `releases/release2/schema/extension/trade/TradeResource/v1/profile.json` | Regenerate / assess | O02 O20 | Synchronize schema pack and metadata only where affected; preserve IRI and attachment semantics. |
| F014 | `releases/release2/schema/extension/trade/TradeResource/v1/README.md` | Modify / assess | O02 O20 | Explain optionality and examples; no Storefront complexity. |
| F015 | `releases/release2/schema/extension/trade/TradeOffer/v1/attributes.yaml` | Modify / assess | O03 O04 O05 O20 | Author only necessary changes; verify inherited fields before adding. |
| F016 | `releases/release2/schema/extension/trade/TradeOffer/v1/schema.json` | Regenerate / assess | O03 O04 O05 O20 | Synchronize schema pack and metadata only where affected; preserve IRI and attachment semantics. |
| F017 | `releases/release2/schema/extension/trade/TradeOffer/v1/context.jsonld` | Regenerate / assess | O03 O04 O05 O20 | Synchronize schema pack and metadata only where affected; preserve IRI and attachment semantics. |
| F018 | `releases/release2/schema/extension/trade/TradeOffer/v1/vocab.jsonld` | Regenerate / assess | O03 O04 O05 O20 | Synchronize schema pack and metadata only where affected; preserve IRI and attachment semantics. |
| F019 | `releases/release2/schema/extension/trade/TradeOffer/v1/renderer.json` | Regenerate / assess | O03 O04 O05 O20 | Synchronize schema pack and metadata only where affected; preserve IRI and attachment semantics. |
| F020 | `releases/release2/schema/extension/trade/TradeOffer/v1/profile.json` | Regenerate / assess | O03 O04 O05 O20 | Synchronize schema pack and metadata only where affected; preserve IRI and attachment semantics. |
| F021 | `releases/release2/schema/extension/trade/TradeOffer/v1/README.md` | Modify / assess | O03 O04 O05 O20 | Explain optionality and examples; no Storefront complexity. |
| F022 | `releases/release2/schema/extension/trade/TradeCommitment/v1/attributes.yaml` | Modify / assess | O06 O07 | Author only necessary changes; verify inherited fields before adding. |
| F023 | `releases/release2/schema/extension/trade/TradeCommitment/v1/schema.json` | Regenerate / assess | O06 O07 | Synchronize schema pack and metadata only where affected; preserve IRI and attachment semantics. |
| F024 | `releases/release2/schema/extension/trade/TradeCommitment/v1/context.jsonld` | Regenerate / assess | O06 O07 | Synchronize schema pack and metadata only where affected; preserve IRI and attachment semantics. |
| F025 | `releases/release2/schema/extension/trade/TradeCommitment/v1/vocab.jsonld` | Regenerate / assess | O06 O07 | Synchronize schema pack and metadata only where affected; preserve IRI and attachment semantics. |
| F026 | `releases/release2/schema/extension/trade/TradeCommitment/v1/renderer.json` | Regenerate / assess | O06 O07 | Synchronize schema pack and metadata only where affected; preserve IRI and attachment semantics. |
| F027 | `releases/release2/schema/extension/trade/TradeCommitment/v1/profile.json` | Regenerate / assess | O06 O07 | Synchronize schema pack and metadata only where affected; preserve IRI and attachment semantics. |
| F028 | `releases/release2/schema/extension/trade/TradeCommitment/v1/README.md` | Modify / assess | O06 O07 | Explain optionality and examples; no Storefront complexity. |
| F029 | `releases/release2/schema/extension/trade/TradePerformance/v1/attributes.yaml` | Modify / assess | O08 O20 | Author only necessary changes; verify inherited fields before adding. |
| F030 | `releases/release2/schema/extension/trade/TradePerformance/v1/schema.json` | Regenerate / assess | O08 O20 | Synchronize schema pack and metadata only where affected; preserve IRI and attachment semantics. |
| F031 | `releases/release2/schema/extension/trade/TradePerformance/v1/context.jsonld` | Regenerate / assess | O08 O20 | Synchronize schema pack and metadata only where affected; preserve IRI and attachment semantics. |
| F032 | `releases/release2/schema/extension/trade/TradePerformance/v1/vocab.jsonld` | Regenerate / assess | O08 O20 | Synchronize schema pack and metadata only where affected; preserve IRI and attachment semantics. |
| F033 | `releases/release2/schema/extension/trade/TradePerformance/v1/renderer.json` | Regenerate / assess | O08 O20 | Synchronize schema pack and metadata only where affected; preserve IRI and attachment semantics. |
| F034 | `releases/release2/schema/extension/trade/TradePerformance/v1/profile.json` | Regenerate / assess | O08 O20 | Synchronize schema pack and metadata only where affected; preserve IRI and attachment semantics. |
| F035 | `releases/release2/schema/extension/trade/TradePerformance/v1/README.md` | Modify / assess | O08 O20 | Explain optionality and examples; no Storefront complexity. |
| F036 | `releases/release2/schema/extension/trade/TradeContract/v1/attributes.yaml` | Modify / assess | O10 | Author only necessary changes; verify inherited fields before adding. |
| F037 | `releases/release2/schema/extension/trade/TradeContract/v1/schema.json` | Regenerate / assess | O10 | Synchronize schema pack and metadata only where affected; preserve IRI and attachment semantics. |
| F038 | `releases/release2/schema/extension/trade/TradeContract/v1/context.jsonld` | Regenerate / assess | O10 | Synchronize schema pack and metadata only where affected; preserve IRI and attachment semantics. |
| F039 | `releases/release2/schema/extension/trade/TradeContract/v1/vocab.jsonld` | Regenerate / assess | O10 | Synchronize schema pack and metadata only where affected; preserve IRI and attachment semantics. |
| F040 | `releases/release2/schema/extension/trade/TradeContract/v1/renderer.json` | Regenerate / assess | O10 | Synchronize schema pack and metadata only where affected; preserve IRI and attachment semantics. |
| F041 | `releases/release2/schema/extension/trade/TradeContract/v1/profile.json` | Regenerate / assess | O10 | Synchronize schema pack and metadata only where affected; preserve IRI and attachment semantics. |
| F042 | `releases/release2/schema/extension/trade/TradeContract/v1/README.md` | Modify / assess | O10 | Explain optionality and examples; no Storefront complexity. |
| F043 | `releases/release2/schema/extension/trade/TradeConsideration/v1/attributes.yaml` | Modify / assess | O11 | Author only necessary changes; verify inherited fields before adding. |
| F044 | `releases/release2/schema/extension/trade/TradeConsideration/v1/schema.json` | Regenerate / assess | O11 | Synchronize schema pack and metadata only where affected; preserve IRI and attachment semantics. |
| F045 | `releases/release2/schema/extension/trade/TradeConsideration/v1/context.jsonld` | Regenerate / assess | O11 | Synchronize schema pack and metadata only where affected; preserve IRI and attachment semantics. |
| F046 | `releases/release2/schema/extension/trade/TradeConsideration/v1/vocab.jsonld` | Regenerate / assess | O11 | Synchronize schema pack and metadata only where affected; preserve IRI and attachment semantics. |
| F047 | `releases/release2/schema/extension/trade/TradeConsideration/v1/renderer.json` | Regenerate / assess | O11 | Synchronize schema pack and metadata only where affected; preserve IRI and attachment semantics. |
| F048 | `releases/release2/schema/extension/trade/TradeConsideration/v1/profile.json` | Regenerate / assess | O11 | Synchronize schema pack and metadata only where affected; preserve IRI and attachment semantics. |
| F049 | `releases/release2/schema/extension/trade/TradeConsideration/v1/README.md` | Modify / assess | O11 | Explain optionality and examples; no Storefront complexity. |
| F050 | `releases/release2/schema/extension/trade/TradeSettlement/v1/attributes.yaml` | Assess | O14 | Author only necessary changes; verify inherited fields before adding. |
| F051 | `releases/release2/schema/extension/trade/TradeSettlement/v1/schema.json` | Regenerate / assess | O14 | Synchronize schema pack and metadata only where affected; preserve IRI and attachment semantics. |
| F052 | `releases/release2/schema/extension/trade/TradeSettlement/v1/context.jsonld` | Regenerate / assess | O14 | Synchronize schema pack and metadata only where affected; preserve IRI and attachment semantics. |
| F053 | `releases/release2/schema/extension/trade/TradeSettlement/v1/vocab.jsonld` | Regenerate / assess | O14 | Synchronize schema pack and metadata only where affected; preserve IRI and attachment semantics. |
| F054 | `releases/release2/schema/extension/trade/TradeSettlement/v1/renderer.json` | Regenerate / assess | O14 | Synchronize schema pack and metadata only where affected; preserve IRI and attachment semantics. |
| F055 | `releases/release2/schema/extension/trade/TradeSettlement/v1/profile.json` | Regenerate / assess | O14 | Synchronize schema pack and metadata only where affected; preserve IRI and attachment semantics. |
| F056 | `releases/release2/schema/extension/trade/TradeSettlement/v1/README.md` | Modify / assess | O14 | Explain optionality and examples; no Storefront complexity. |
| F057 | `releases/release2/schema/extension/trade/TradeParticipant/v1/attributes.yaml` | Retain | O16 | Author only necessary changes; verify inherited fields before adding. |
| F058 | `releases/release2/schema/extension/trade/TradeParticipant/v1/schema.json` | Retain | O16 | Synchronize schema pack and metadata only where affected; preserve IRI and attachment semantics. |
| F059 | `releases/release2/schema/extension/trade/TradeParticipant/v1/context.jsonld` | Retain | O16 | Synchronize schema pack and metadata only where affected; preserve IRI and attachment semantics. |
| F060 | `releases/release2/schema/extension/trade/TradeParticipant/v1/vocab.jsonld` | Retain | O16 | Synchronize schema pack and metadata only where affected; preserve IRI and attachment semantics. |
| F061 | `releases/release2/schema/extension/trade/TradeParticipant/v1/renderer.json` | Retain | O16 | Synchronize schema pack and metadata only where affected; preserve IRI and attachment semantics. |
| F062 | `releases/release2/schema/extension/trade/TradeParticipant/v1/profile.json` | Retain | O16 | Synchronize schema pack and metadata only where affected; preserve IRI and attachment semantics. |
| F063 | `releases/release2/schema/extension/trade/TradeParticipant/v1/README.md` | Retain | O16 | Explain optionality and examples; no Storefront complexity. |
| F064 | `releases/release2/schema/common/Payment/v1/attributes.yaml` | Assess | O12 | Common impact review across Trade and Logistics; change only for demonstrated gap. |
| F065 | `releases/release2/schema/common/Payment/v1/schema.json` | Regenerate if changed | O12 | Validate common-schema regression; synchronize context/vocab/profile/renderer if needed. |
| F066 | `releases/release2/schema/common/Settlement/v1/attributes.yaml` | Assess | O13 | Common impact review across Trade and Logistics; change only for demonstrated gap. |
| F067 | `releases/release2/schema/common/Settlement/v1/schema.json` | Regenerate if changed | O13 | Validate common-schema regression; synchronize context/vocab/profile/renderer if needed. |
| F068 | `releases/release2/schema/common/Grievance/v1/attributes.yaml` | Assess | O15 | Common impact review across Trade and Logistics; change only for demonstrated gap. |
| F069 | `releases/release2/schema/common/Grievance/v1/schema.json` | Regenerate if changed | O15 | Validate common-schema regression; synchronize context/vocab/profile/renderer if needed. |
| F070 | `releases/release2/schema/common/IdentifiableLocation/v1/attributes.yaml` | Retain | O19 | Common impact review across Trade and Logistics; change only for demonstrated gap. |
| F071 | `releases/release2/schema/common/IdentifiableLocation/v1/schema.json` | Retain | O19 | Validate common-schema regression; synchronize context/vocab/profile/renderer if needed. |
| F072 | `releases/release2/schema/common/Address/v1/attributes.yaml` | Retain | O19 | Common impact review across Trade and Logistics; change only for demonstrated gap. |
| F073 | `releases/release2/schema/common/Address/v1/schema.json` | Retain | O19 | Validate common-schema regression; synchronize context/vocab/profile/renderer if needed. |
| F074 | `releases/release2/schema/common/Tax/v1/attributes.yaml` | Retain | O19 | Common impact review across Trade and Logistics; change only for demonstrated gap. |
| F075 | `releases/release2/schema/common/Tax/v1/schema.json` | Retain | O19 | Validate common-schema regression; synchronize context/vocab/profile/renderer if needed. |
| F076 | `releases/release2/schema/common/BusinessRegistration/v1/attributes.yaml` | Retain | O19 | Common impact review across Trade and Logistics; change only for demonstrated gap. |
| F077 | `releases/release2/schema/common/BusinessRegistration/v1/schema.json` | Retain | O19 | Validate common-schema regression; synchronize context/vocab/profile/renderer if needed. |
| F078 | `releases/release2/schema/common/IONParticipant/v1/attributes.yaml` | Retain | O19 | Common impact review across Trade and Logistics; change only for demonstrated gap. |
| F079 | `releases/release2/schema/common/IONParticipant/v1/schema.json` | Retain | O19 | Validate common-schema regression; synchronize context/vocab/profile/renderer if needed. |
| F080 | `releases/release2/schema/common/ParticipantExtension/v1/attributes.yaml` | Retain | O19 | Common impact review across Trade and Logistics; change only for demonstrated gap. |
| F081 | `releases/release2/schema/common/ParticipantExtension/v1/schema.json` | Retain | O19 | Validate common-schema regression; synchronize context/vocab/profile/renderer if needed. |
| F082 | `releases/release2/schema/extension/trade/TradePerformanceStates/v1/states.yaml` | Modify | O09 | Keep canonical code meanings; add transitions/branches as needed. |
| F083 | `releases/release2/schema/extension/trade/TradePerformanceStates/v1/README.md` | Modify | O09 | State ownership and terminal aggregation. |
| F084 | `releases/release2/flows/trade/patterns/storefront/v1/pattern.yaml` | Modify / assess | O01 O05 O07 O08 O09 O10 O11 O12 O17 O18 O21 | Keep base journey simple; marketplace fee wording and separate provider orders; synchronize profile. |
| F085 | `releases/release2/flows/trade/patterns/storefront/v1/profile.json` | Modify / assess | O01 O05 O07 O08 O09 O10 O11 O12 O17 O18 O21 | Keep base journey simple; marketplace fee wording and separate provider orders; synchronize profile. |
| F086 | `releases/release2/flows/trade/patterns/storefront/v1/README.md` | Modify / assess | O01 O05 O07 O08 O09 O10 O11 O12 O17 O18 O21 | Keep base journey simple; marketplace fee wording and separate provider orders; synchronize profile. |
| F087 | `releases/release2/flows/trade/patterns/storefront/v1/docs/01-happy-path.md` | Modify / assess | O01 O05 O07 O08 O09 O10 O11 O12 O17 O18 O21 | Keep base journey simple; marketplace fee wording and separate provider orders; synchronize profile. |
| F088 | `releases/release2/flows/trade/patterns/marketplace-listed/v1/pattern.yaml` | Modify / assess | O04 O10 O11 O13 O16 O21 | Keep base journey simple; marketplace fee wording and separate provider orders; synchronize profile. |
| F089 | `releases/release2/flows/trade/patterns/marketplace-listed/v1/profile.json` | Modify / assess | O04 O10 O11 O13 O16 O21 | Keep base journey simple; marketplace fee wording and separate provider orders; synchronize profile. |
| F090 | `releases/release2/flows/trade/patterns/marketplace-listed/v1/README.md` | Modify / assess | O04 O10 O11 O13 O16 O21 | Keep base journey simple; marketplace fee wording and separate provider orders; synchronize profile. |
| F091 | `releases/release2/flows/trade/patterns/marketplace-listed/v1/docs/01-happy-path.md` | Modify / assess | O04 O10 O11 O13 O16 O21 | Keep base journey simple; marketplace fee wording and separate provider orders; synchronize profile. |
| F092 | `releases/release2/flows/trade/patterns/marketplace-inhouse/v1/pattern.yaml` | Modify / assess | O01 O10 O13 O16 O21 | Keep base journey simple; marketplace fee wording and separate provider orders; synchronize profile. |
| F093 | `releases/release2/flows/trade/patterns/marketplace-inhouse/v1/profile.json` | Modify / assess | O01 O10 O13 O16 O21 | Keep base journey simple; marketplace fee wording and separate provider orders; synchronize profile. |
| F094 | `releases/release2/flows/trade/patterns/marketplace-inhouse/v1/README.md` | Modify / assess | O01 O10 O13 O16 O21 | Keep base journey simple; marketplace fee wording and separate provider orders; synchronize profile. |
| F095 | `releases/release2/flows/trade/patterns/marketplace-inhouse/v1/docs/01-happy-path.md` | Modify / assess | O01 O10 O13 O16 O21 | Keep base journey simple; marketplace fee wording and separate provider orders; synchronize profile. |
| F096 | `releases/release2/flows/trade/patterns/quick-commerce/v1/pattern.yaml` | Add (proposed) | O01 O02 O05 O09 O10 O21 | Reuse Storefront/common variants; OFD candidate merge first; no standalone dark-store/cloud-kitchen schema. |
| F097 | `releases/release2/flows/trade/patterns/quick-commerce/v1/profile.json` | Add (proposed) | O01 O02 O05 O09 O10 O21 | Reuse Storefront/common variants; OFD candidate merge first; no standalone dark-store/cloud-kitchen schema. |
| F098 | `releases/release2/flows/trade/patterns/quick-commerce/v1/README.md` | Add (proposed) | O01 O02 O05 O09 O10 O21 | Reuse Storefront/common variants; OFD candidate merge first; no standalone dark-store/cloud-kitchen schema. |
| F099 | `releases/release2/flows/trade/patterns/quick-commerce/v1/docs/01-happy-path.md` | Add (proposed) | O01 O02 O05 O09 O10 O21 | Reuse Storefront/common variants; OFD candidate merge first; no standalone dark-store/cloud-kitchen schema. |
| F100 | `releases/release2/flows/trade/patterns/online-food-delivery/v1/pattern.yaml` | Add (proposed) | O01 O02 O06 O08 O09 O10 O15 O20 | Reuse Storefront/common variants; OFD candidate merge first; no standalone dark-store/cloud-kitchen schema. |
| F101 | `releases/release2/flows/trade/patterns/online-food-delivery/v1/profile.json` | Add (proposed) | O01 O02 O06 O08 O09 O10 O15 O20 | Reuse Storefront/common variants; OFD candidate merge first; no standalone dark-store/cloud-kitchen schema. |
| F102 | `releases/release2/flows/trade/patterns/online-food-delivery/v1/README.md` | Add (proposed) | O01 O02 O06 O08 O09 O10 O15 O20 | Reuse Storefront/common variants; OFD candidate merge first; no standalone dark-store/cloud-kitchen schema. |
| F103 | `releases/release2/flows/trade/patterns/online-food-delivery/v1/docs/01-happy-path.md` | Add (proposed) | O01 O02 O06 O08 O09 O10 O15 O20 | Reuse Storefront/common variants; OFD candidate merge first; no standalone dark-store/cloud-kitchen schema. |
| F104 | `releases/release2/flows/trade/variants/during-transaction/v1/variant.yaml` | Modify | O05 O08 O11 O12 O17 | Existing branches first; context.try preview already implemented; add applicable patterns and missing behavior. |
| F105 | `releases/release2/flows/trade/variants/during-transaction/v1/profile.json` | Modify | O05 O08 O11 O12 O17 | Existing branches first; context.try preview already implemented; add applicable patterns and missing behavior. |
| F106 | `releases/release2/flows/trade/variants/during-transaction/v1/README.md` | Modify | O05 O08 O11 O12 O17 | Existing branches first; context.try preview already implemented; add applicable patterns and missing behavior. |
| F107 | `releases/release2/flows/trade/variants/cancellation/v1/variant.yaml` | Modify | O03 O07 O09 O10 O11 O12 | Existing branches first; context.try preview already implemented; add applicable patterns and missing behavior. |
| F108 | `releases/release2/flows/trade/variants/cancellation/v1/profile.json` | Modify | O03 O07 O09 O10 O11 O12 | Existing branches first; context.try preview already implemented; add applicable patterns and missing behavior. |
| F109 | `releases/release2/flows/trade/variants/cancellation/v1/README.md` | Modify | O03 O07 O09 O10 O11 O12 | Existing branches first; context.try preview already implemented; add applicable patterns and missing behavior. |
| F110 | `releases/release2/flows/trade/variants/post-confirmation/v1/variant.yaml` | Add (proposed) | O07 O08 O09 O10 | Consolidate common branches; create companion profile/README only if separate variant warranted. |
| F111 | `releases/release2/flows/trade/variants/reverse-fulfilment/v1/variant.yaml` | Add (proposed) | O08 O09 O10 O12 O15 | Consolidate common branches; create companion profile/README only if separate variant warranted. |
| F112 | `releases/release2/flows/trade/variants/payment-recovery/v1/variant.yaml` | Add (proposed) | O12 O17 | Consolidate common branches; create companion profile/README only if separate variant warranted. |
| F113 | `docs/ION_Resource_Categories.md` | Modify | O02 O20 | Align scope, migration, applicability and implementation guidance; no premature Ready claim. |
| F114 | `docs/ION_Entity_Hierarchy_Model.md` | Modify | O01 O02 O20 | Align scope, migration, applicability and implementation guidance; no premature Ready claim. |
| F115 | `docs/ION_Developer_Integration_Handbook.md` | Modify | O17 O21 | Align scope, migration, applicability and implementation guidance; no premature Ready claim. |
| F116 | `docs/ION Buyer App (BAP BNP) Reference Architecture and Build Inventory.md` | Modify | O10 O12 O17 O21 | Align scope, migration, applicability and implementation guidance; no premature Ready claim. |
| F117 | `docs/ION Seller App (SNP BPP) Reference Architecture and Build Inventory.md` | Modify | O10 O12 O17 O21 | Align scope, migration, applicability and implementation guidance; no premature Ready claim. |
| F118 | `releases/release2/flows/trade/README.md` | Modify | O20 O21 | Align scope, migration, applicability and implementation guidance; no premature Ready claim. |
| F119 | `releases/release2/README.md` | Modify | O20 O21 | Align scope, migration, applicability and implementation guidance; no premature Ready claim. |
| F120 | `CHANGELOG.md` | Modify | O01–O21 | Align scope, migration, applicability and implementation guidance; no premature Ready claim. |
| F121 | `releases/release2/schema/core/api/v2.0.0/ion-beckn.yaml` | Retain / assess | O17 O18 | No new API expected; only edit if concrete existing incompatibility proven. |
| F122 | `releases/release2/schema/core/api/v2.0.0/ion-additional.yaml` | Retain / assess | O17 O18 | No new API expected; only edit if concrete existing incompatibility proven. |
| F123 | `policies/cancellation/v1/standard.yaml` | Assess / reuse | O02 O03 O08 O09 O10 O12 O13 O20 | Check applicability; prefer new version or new policy over changing existing policy IRI meaning. |
| F124 | `policies/cancellation/v1/mto-nofee-before-prepare.yaml` | Assess / reuse | O02 O03 O08 O09 O10 O12 O13 O20 | Check applicability; prefer new version or new policy over changing existing policy IRI meaning. |
| F125 | `policies/return/v1/standard-7d-buyerpays.yaml` | Assess / reuse | O02 O03 O08 O09 O10 O12 O13 O20 | Check applicability; prefer new version or new policy over changing existing policy IRI meaning. |
| F126 | `policies/return/v1/none.yaml` | Assess / reuse | O02 O03 O08 O09 O10 O12 O13 O20 | Check applicability; prefer new version or new policy over changing existing policy IRI meaning. |
| F127 | `policies/re-attempt/v1/standard-2-one-fee.yaml` | Assess / reuse | O02 O03 O08 O09 O10 O12 O13 O20 | Check applicability; prefer new version or new policy over changing existing policy IRI meaning. |
| F128 | `policies/payment-terms/v1/upfront-full.yaml` | Assess / reuse | O02 O03 O08 O09 O10 O12 O13 O20 | Check applicability; prefer new version or new policy over changing existing policy IRI meaning. |
| F129 | `policies/payment-terms/v1/cod-full.yaml` | Assess / reuse | O02 O03 O08 O09 O10 O12 O13 O20 | Check applicability; prefer new version or new policy over changing existing policy IRI meaning. |
| F130 | `policies/settlement/v1/after-delivery-1d.yaml` | Assess / reuse | O02 O03 O08 O09 O10 O12 O13 O20 | Check applicability; prefer new version or new policy over changing existing policy IRI meaning. |
| F131 | `policies/taxonomy/v1/shopify-product-2026-08.yaml` | Assess / reuse | O02 O03 O08 O09 O10 O12 O13 O20 | Check applicability; prefer new version or new policy over changing existing policy IRI meaning. |
| F132 | `policies/cancellation/v1/ofd-preparation.yaml` | Add if necessary (proposed) | O10 O20 | Only if existing mto/other cancellation policies insufficient. |
| F133 | `policies/registry.json` | Regenerate | O02 O10 O20 | Resolve every concrete policy IRI and preserve existing entries. |
| F134 | `releases/release2/rules/rego/ion/release2/trade/offer_mechanics.rego` | Assess / modify | O03 O06 | Update rules only where current coverage insufficient. |
| F135 | `releases/release2/rules/tests/trade/offer_mechanics_test.rego` | Modify / assess | O03 O06 | Positive and negative regression for affected rules. |
| F136 | `releases/release2/rules/rego/ion/release2/trade/offer_price.rego` | Assess / modify | O04 O11 | Update rules only where current coverage insufficient. |
| F137 | `releases/release2/rules/tests/trade/offer_price_test.rego` | Modify / assess | O04 O11 | Positive and negative regression for affected rules. |
| F138 | `releases/release2/rules/rego/ion/release2/trade/provider.rego` | Assess / modify | O01 | Update rules only where current coverage insufficient. |
| F139 | `releases/release2/rules/tests/trade/provider_test.rego` | Modify / assess | O01 | Positive and negative regression for affected rules. |
| F140 | `releases/release2/rules/rego/ion/release2/trade/resource_categorisation.rego` | Assess / modify | O02 | Update rules only where current coverage insufficient. |
| F141 | `releases/release2/rules/tests/trade/resource_categorisation_test.rego` | Modify / assess | O02 | Positive and negative regression for affected rules. |
| F142 | `releases/release2/rules/rego/ion/release2/trade/resource_variants.rego` | Assess / modify | O02 O06 | Update rules only where current coverage insufficient. |
| F143 | `releases/release2/rules/tests/trade/resource_variants_test.rego` | Modify / assess | O02 O06 | Positive and negative regression for affected rules. |
| F144 | `releases/release2/rules/rego/ion/release2/common/payment.rego` | Assess / modify | O12 | Update rules only where current coverage insufficient. |
| F145 | `releases/release2/rules/tests/common/payment_test.rego` | Modify / assess | O12 | Positive and negative regression for affected rules. |
| F146 | `releases/release2/rules/rego/ion/release2/trade/lifecycle.rego` | Add if suitable (proposed) | O07 O08 O09 O10 O17 | Validate payload-local invariants; stateful/cross-message checks belong in test harness, not stateless Rego. |
| F147 | `releases/release2/rules/tests/trade/lifecycle_test.rego` | Add if needed (proposed) | O07 O08 O09 O10 O17 | Test actual new rules; do not pretend stateless rules verify runtime history. |
| F148 | `releases/release2/rules/rego/ion/release2/trade/financial_integrity.rego` | Add if suitable (proposed) | O03 O04 O11 O12 O13 | Validate payload-local invariants; stateful/cross-message checks belong in test harness, not stateless Rego. |
| F149 | `releases/release2/rules/tests/trade/financial_integrity_test.rego` | Add if needed (proposed) | O03 O04 O11 O12 O13 | Test actual new rules; do not pretend stateless rules verify runtime history. |
| F150 | `releases/release2/errors/trade.yaml` | Assess / regenerate | O02 O09 O17 O20 | Add error codes only if needed; rebuild registered policy data/bundle/checksums; signing requires authorised release process. |
| F151 | `releases/release2/errors/registry.json` | Assess / regenerate | O02 O09 O17 O20 | Add error codes only if needed; rebuild registered policy data/bundle/checksums; signing requires authorised release process. |
| F152 | `releases/release2/rules/registry.json` | Assess / regenerate | O02 O09 O17 O20 | Add error codes only if needed; rebuild registered policy data/bundle/checksums; signing requires authorised release process. |
| F153 | `releases/release2/rules/data/data.json` | Assess / regenerate | O02 O09 O17 O20 | Add error codes only if needed; rebuild registered policy data/bundle/checksums; signing requires authorised release process. |
| F154 | `releases/release2/rules/bundles/ion-release2-policy.tar.gz` | Assess / regenerate | O02 O09 O17 O20 | Add error codes only if needed; rebuild registered policy data/bundle/checksums; signing requires authorised release process. |
| F155 | `releases/release2/release.yaml` | Assess / regenerate | O02 O09 O17 O20 | Add error codes only if needed; rebuild registered policy data/bundle/checksums; signing requires authorised release process. |
| F156 | `tools/release/validate_trade_connections.rb` | Assess / extend tests | O17 O20 O21 | Check new pattern discovery, links, refs and full release validation; avoid changing validators to hide errors. |
| F157 | `tools/release/validate_release.rb` | Assess / extend tests | O17 O20 O21 | Check new pattern discovery, links, refs and full release validation; avoid changing validators to hide errors. |
| F158 | `tools/release/validate_release_scope.rb` | Assess / extend tests | O17 O20 O21 | Check new pattern discovery, links, refs and full release validation; avoid changing validators to hide errors. |
| F159 | `releases/release2/flows/trade/patterns/storefront/v1/examples/catalog_publish_VARIANTS.json` | Retain / extend via focused variation | O01 O02 O03 O05 | Keep existing valid minimal journey; add separate variation only for uncovered behaviour. |
| F160 | `releases/release2/flows/trade/patterns/storefront/v1/examples/on_select.json` | Retain / extend via focused variation | O04 O11 | Keep existing valid minimal journey; add separate variation only for uncovered behaviour. |
| F161 | `releases/release2/flows/trade/patterns/storefront/v1/examples/on_init.json` | Retain / extend via focused variation | O12 | Keep existing valid minimal journey; add separate variation only for uncovered behaviour. |
| F162 | `releases/release2/flows/trade/patterns/storefront/v1/examples/confirm.json` | Retain / extend via focused variation | O12 O17 | Keep existing valid minimal journey; add separate variation only for uncovered behaviour. |
| F163 | `releases/release2/flows/trade/patterns/storefront/v1/examples/on_confirm.json` | Retain / extend via focused variation | O17 | Keep existing valid minimal journey; add separate variation only for uncovered behaviour. |
| F164 | `releases/release2/flows/trade/patterns/storefront/v1/examples/update_preview.json` | Retain / extend via focused variation | O10 | Keep existing valid minimal journey; add separate variation only for uncovered behaviour. |
| F165 | `releases/release2/flows/trade/patterns/storefront/v1/examples/on_update_preview.json` | Retain / extend via focused variation | O10 | Keep existing valid minimal journey; add separate variation only for uncovered behaviour. |
| F166 | `releases/release2/flows/trade/patterns/storefront/v1/examples/cancel_preview.json` | Retain / extend via focused variation | O10 | Keep existing valid minimal journey; add separate variation only for uncovered behaviour. |
| F167 | `releases/release2/flows/trade/patterns/storefront/v1/examples/on_cancel.json` | Retain / extend via focused variation | O10 O11 | Keep existing valid minimal journey; add separate variation only for uncovered behaviour. |
| F168 | `releases/release2/flows/trade/patterns/storefront/v1/examples/on_reconcile.json` | Retain / extend via focused variation | O13 | Keep existing valid minimal journey; add separate variation only for uncovered behaviour. |
| F169 | `releases/release2/flows/trade/patterns/storefront/v1/examples/reconcile.json` | Retain / extend via focused variation | O13 | Keep existing valid minimal journey; add separate variation only for uncovered behaviour. |
| F170 | `releases/release2/flows/trade/patterns/storefront/v1/examples/rate.json` | Retain / extend via focused variation | O18 | Keep existing valid minimal journey; add separate variation only for uncovered behaviour. |
| F171 | `releases/release2/flows/trade/patterns/storefront/v1/examples/on_rate.json` | Retain / extend via focused variation | O18 | Keep existing valid minimal journey; add separate variation only for uncovered behaviour. |

## 4. Breaking changes and compatibility — separate approval gate
No code has changed yet. **B01 is a definite semantic migration if the previous classification is retired; B02–B07 are potential or conditional breaking changes.** Do not describe every additive feature as backwards compatible until tested.

| ID | Baseline evidence | Proposed change / impact | Mitigation and acceptance |
|---|---|---|---|
| B01 | `docs/ION_Resource_Categories.md` assigns HSC-restaurant-ordering to Hospitality; `docs/ION_Entity_Hierarchy_Model.md` repeats it. R2 manifest currently excludes Hospitality. | Moving prepared-food ordering to Trade changes CRC/sector routing expectations. Existing clients using old CRC may fail discovery/routing if removed. New Trade CRC identifier not yet agreed. | Approve new CRC and transition/alias treatment; keep reservation CRC unchanged; coordinate ONIX routing/config and any older participant; no R1 rewrite. |
| B02 | Marketplace Listed pattern explicitly uses PLATFORM_FEE for marketplace commission; TradeConsideration already has buyerFinderFee; TradeOffer.priceModel means FIXED/DYNAMIC/TIERED. | Separate cost-plus vs all-inclusive and internal marketplace fee; old fee interpretation may yield double or incorrect commission. | Keep priceModel semantics; optional distinct permission; document existing fee migration and default; test both payment directions and off-network markup; no automatic fee reinterpretation. |
| B03 | TradePerformanceStates states Contract ACTIVE at on_confirm, not at received ACK. | Confirmation completion requires accepted on_confirm acknowledged by BAP; existing implementation may execute earlier. | Define local accepted vs exchange-complete states without changing Beckn enum; durable retry and recovery; test lost ACK, callback and duplicate confirmation. |
| B04 | Existing state guidance says contract COMPLETE at DELIVERED; cancellation variant already has full/partial and preview. | Multi-shipment completion and post-delivery return/exchange can conflict with single-shipment assumptions; quantity reduction API semantics may differ. | Preserve existing full-line cancel and context.try; aggregate relevant performance states; allow independent reverse lifecycle; validate existing single delivery examples. |
| B05 | Existing mechanics/subsidy fields and reconciliation commission, adjustments and accord. | New promotion allocation and final fee agreement could change calculations for existing clients; refund amount assumptions may conflict with off-network discounts. | Specify deterministic allocation and rounding; distinguish original agreement vs mutual adjustment; preserve accepted records; regression on existing monetary fixtures. |
| B06 | Performance status is open in Beckn but canonical ION states are interpreted by clients; schema packs include enums. | New optional fields, fee codes, modes or statuses can break strict parsers or exhaustive switches. | No new universally required fields; pattern-specific opt-in; preserve old values and mappings; test strict and basic clients. |
| B07 | Existing retry/ACK/preview flows and message IDs. | Stronger dedup/state rules can reject formerly tolerated requests or ambiguous callbacks. | Document correlation scope and duplicate/conflict treatment; test unchanged valid traffic; explicit error rather than silent mutation. |

### Explicitly excluded changes
No removal/rename of existing properties, no required-field expansion for basic Storefront, no new mandatory ONIX capability profiles, no new API unless a proven gap is approved, no changes to published R1 or vendored Beckn sources. Do not change the meaning of an existing policy IRI; version or add policies where needed. No combined multi-provider network order, no SEAM fund movement implementation.

## 5. Requirement trace and minimal examples
| Requirement | Name (baseline) | Object IDs | Evidence package |
|---|---|---|---|
| C01 | Seller publishes catalogue | O01, O16 | E01 E10 E11; E08 E09 |
| C02 | Size, colour and other variants | O02, O06 | E01 E10 E11; E11 E12 |
| C03 | Stock, opening hours, serviceable areas | O01, O02, O05 | E01 E10 E11; E02 E03 E10 |
| C04 | Search by text, category, location | O02 | E01 E10 E11 |
| C05 | Price and tax breakup | O04, O11 | E02 E08; E02 E04 E05 E08 |
| C06 | Delivery charge | O05, O11 | E02 E03 E10; E02 E04 E05 E08 |
| C07 | Packaging, platform and other fees | O11 | E02 E04 E05 E08 |
| C08 | Discounts and price markdowns | O03, O11 | E01 E02 E05; E02 E04 E05 E08 |
| C09 | Coupons and bundle offers | O03, O11 | E01 E02 E05; E02 E04 E05 E08 |
| C10 | Quote before checkout | O04, O10 | E02 E08; E05 E07 E08 E09 E13 E14 |
| C11 | Home delivery | O08 | E03 E05 E06 E07 E11 |
| C12 | Self pickup | O05, O08 | E02 E03 E10; E03 E05 E06 E07 E11 |
| C13 | Delivery speed options | O05, O08 | E02 E03 E10; E03 E05 E06 E07 E11 |
| C14 | Checkout and prepaid payment | O12, O16 | E04 E12 E13; E08 E09 |
| C15 | Cash on delivery | O12 | E04 E12 E13 |
| C16 | Order confirmation | O10, O12, O17 | E05 E07 E08 E09 E13 E14; E04 E12 E13; E13 E14 |
| C17 | Status updates and tracking | O08, O09 | E03 E05 E06 E07 E11; E05 E06 E07 E11 E12 |
| C18 | Different items in separate shipments | O07, O08, O11 | E05 E07; E03 E05 E06 E07 E11; E02 E04 E05 E08 |
| C19 | Units of one item split across shipments | O07, O08, O11 | E05 E07; E03 E05 E06 E07 E11; E02 E04 E05 E08 |
| C20 | Change delivery instructions | O08, O10, O19 | E03 E05 E06 E07 E11; E05 E07 E08 E09 E13 E14; Existing regression |
| C21 | Buyer changes quantity | O03, O07, O10, O11 | E01 E02 E05; E05 E07; E05 E07 E08 E09 E13 E14; E02 E04 E05 E08 |
| C22 | Seller cannot supply all units | O03, O07, O10, O11 | E01 E02 E05; E05 E07; E05 E07 E08 E09 E13 E14; E02 E04 E05 E08 |
| C23 | Failed delivery | O08, O09, O19 | E03 E05 E06 E07 E11; E05 E06 E07 E11 E12; Existing regression |
| C24 | Buyer cancels order | O10, O17 | E05 E07 E08 E09 E13 E14; E13 E14 |
| C25 | Buyer cancels some items | O07, O10, O17 | E05 E07; E05 E07 E08 E09 E13 E14; E13 E14 |
| C26 | Seller cancels | O10 | E05 E07 E08 E09 E13 E14 |
| C27 | Refund after cancellation | O11, O12, O13, O14 | E02 E04 E05 E08; E04 E12 E13; E04 E07 E08; E07 |
| C28 | Return and refund | O07, O08, O09, O10, O19 | E05 E07; E03 E05 E06 E07 E11; E05 E06 E07 E11 E12; E05 E07 E08 E09 E13 E14; Existing regression |
| C29 | Exchange or replacement | O07, O08, O09, O10 | E05 E07; E03 E05 E06 E07 E11; E05 E06 E07 E11 E12; E05 E07 E08 E09 E13 E14 |
| C30 | Support and grievance | O15 | E07 E12 |
| C31 | Ratings | O18 | Existing rate.json/on_rate.json |
| C32 | Settlement and reconciliation | O13, O14, O16 | E04 E07 E08; E07; E08 E09 |
| C33 | Buyer app fee on prepaid orders | O04, O10, O11, O12, O13 | E02 E08; E05 E07 E08 E09 E13 E14; E02 E04 E05 E08; E04 E12 E13; E04 E07 E08 |
| C34 | Buyer app fee on cash on delivery | O04, O11, O12, O13 | E02 E08; E02 E04 E05 E08; E04 E12 E13; E04 E07 E08 |
| C35 | Error handling, correlation, idempotency | O10, O17 | E05 E07 E08 E09 E13 E14; E13 E14 |
| C36 | Optional feature declaration, default off and fallback | O10, O17, O21 | E05 E07 E08 E09 E13 E14; E13 E14; E10 E14 |
| C37 | Payment failure, retry and confirmation recovery | O10, O12, O17 | E05 E07 E08 E09 E13 E14; E04 E12 E13; E13 E14 |
| C38 | Advanced promotion funding, stacking and redemption | O03, O11 | E01 E02 E05; E02 E04 E05 E08 |
| C39 | Partial refund and remedy financial integrity | O03, O11, O12, O13, O14, O15 | E01 E02 E05; E02 E04 E05 E08; E04 E12 E13; E04 E07 E08; E07; E07 E12 |
| C40 | Product category and resource classification | O02, O19 | E01 E10 E11; Existing regression |
| SF-01 | Standard retail lifecycle, including return-to-origin and returns | O09, O21 | E05 E06 E07 E11 E12; E10 E14 |
| ML-01 | Provider ownership, listed offers, seller obligations and BPP routing; no duplicate checkout model | O01, O04, O10, O16 | E01 E10 E11; E02 E08; E05 E07 E08 E09 E13 E14; E08 E09 |
| MI-01 | Brand/provider catalogue boundaries, fulfillment ownership and settlement allocation | O01, O10, O16 | E01 E10 E11; E05 E07 E08 E09 E13 E14; E08 E09 |
| QC-01 | Rapid stock changes, serviceability, immediate fulfillment; speed tiers not assumed | O01, O05, O08, O21 | E01 E10 E11; E02 E03 E10; E03 E05 E06 E07 E11; E10 E14 |
| OFD-01 | Size variants, required choices, paid extras, selectable meals and packaged goods in one order | O02, O06, O20 | E01 E10 E11; E11 E12 |
| OFD-02 | Closed outlet, sold-out item, unavailable option, outlet-specific menu, serviceable area and refusal | O01, O02, O20 | E01 E10 E11; E11 E12 |
| OFD-03 | Accept, reject, preparing, ready, delay and consistent payment effects | O08, O09, O20 | E03 E05 E06 E07 E11; E05 E06 E07 E11 E12; E11 E12 |
| OFD-04 | Policy-based eligibility before and after preparation; fee and refund | O09, O20 | E05 E06 E07 E11 E12; E11 E12 |
| OFD-05 | Delivery with verification, immediate pickup, failed handover | O05, O08, O09, O20 | E02 E03 E10; E03 E05 E06 E07 E11; E05 E06 E07 E11 E12; E11 E12 |
| OFD-06 | Missing/incorrect food, partial refund and replacement decision; no routine physical return | O06, O15, O20 | E11 E12; E07 E12 |

The E01–E14 identifiers refer to the baseline's logical coverage packages, not fourteen new end-to-end journeys. Reuse existing catalogue, checkout, update/cancel previews, tracking, support, rating and reconciliation fixtures. Only create short branches for unproven semantics. OFD examples must be deduplicated against the missing candidate. Preserve a minimal Storefront fixture unchanged as a regression anchor.

## 6. Implementation sequencing and acceptance
1. Obtain OFD candidate; inspect and reconcile overlapping edits and CRC migration. Approve B01–B07 treatment and unresolved technical questions from baseline section 10.
2. Close commercial model and financial allocation; confirm existing payment/settlement support; avoid modifying common schemas without Logistics regression.
3. Complete common lifecycle and ACK/recovery rules; then QC and OFD profiles. Keep legacy reference patterns unless separately approved for removal.
4. Update source schemas/flows/policies, synchronize generated artifacts using repository tools, add minimum examples and negative fixtures.
5. Validate all 50 requirements, schema/IRI resolution, CRC routing, states, quantity/money conservation, mutual reconciliation, no duplicate payment/refund, R1/basic R2 regression and ONIX runtime. Full OPA validation and signed bundle release must use authorised environment; no test executed for this proposed register.
6. Publish actual diff register with before/after property paths, types, required flags, enum values, schema/IRI version, impacted clients, test result, owner and migration approval. This planning register does not substitute for the final diff.
