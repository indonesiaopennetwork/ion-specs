# ION Trade R2 — Candidate implementation report

**Status: partial implementation candidate; NOT release-ready.** Baseline: uploaded main archive a0e53f4d7116c91448adfc40177ea049a20f58ff (8 December 2026). OFD assumed unmerged, per instruction. No remote repository was modified.

## 1. Actual object-level changes

| Attribute pack | Added optional root properties |
|---|---|
| TradeOffer | `commercialModel`, `deliveryOptions` |
| TradeContract | `commercialModel`, `partialFulfilmentAccepted`, `inventoryReservationExpiresAt` |
| TradeCommitment | `promotionAllocations`, `substitutionForCommitmentId` |
| TradePerformance | `logisticsArrangedBy`, `deliveryOptionId`, `commitmentAllocations`, `relatedPerformanceId`, `estimatedPreparationTime`, `deliveryInstructions`, `deliveryCharge` |
| TradeProvider | `locationRoles` |
| TradeResource | `locationAvailability` |
| TradeConsideration | `additionalChargeDetails` |

Every listed field is optional at the root; nested structured entries have required keys if used. Existing field names and enums were not removed. The state machine adds delivery failure/reattempt, reverse lifecycle transitions, and OFD. Existing schema JSON, context and vocabulary were regenerated. Basic Storefront remains the primary profile; QC and OFD are reference drafts.

## 2. Actual file-level register

55 files modified or added before this report and the source decision documents were copied into the candidate.

| Action | Path |
|---|---|
| Modify | `docs/developer-reference/ION_Entity_Hierarchy_Model.md` |
| Modify | `docs/developer-reference/ION_Resource_Categories.md` |
| Modify | `releases/release2/flows/trade/README.md` |
| Modify | `releases/release2/flows/trade/patterns/marketplace-inhouse/v1/README.md` |
| Modify | `releases/release2/flows/trade/patterns/marketplace-inhouse/v1/docs/01-happy-path.md` |
| Modify | `releases/release2/flows/trade/patterns/marketplace-listed/v1/README.md` |
| Modify | `releases/release2/flows/trade/patterns/marketplace-listed/v1/docs/01-happy-path.md` |
| Modify | `releases/release2/flows/trade/patterns/marketplace-listed/v1/pattern.yaml` |
| Modify | `releases/release2/flows/trade/patterns/storefront/v1/pattern.yaml` |
| Modify | `releases/release2/flows/trade/variants/cancellation/v1/profile.json` |
| Modify | `releases/release2/flows/trade/variants/cancellation/v1/variant.yaml` |
| Modify | `releases/release2/flows/trade/variants/during-transaction/v1/profile.json` |
| Modify | `releases/release2/flows/trade/variants/during-transaction/v1/variant.yaml` |
| Modify | `releases/release2/release.yaml` |
| Modify | `releases/release2/schema/extension/trade/TradeCommitment/v1/attributes.yaml` |
| Modify | `releases/release2/schema/extension/trade/TradeCommitment/v1/context.jsonld` |
| Modify | `releases/release2/schema/extension/trade/TradeCommitment/v1/schema.json` |
| Modify | `releases/release2/schema/extension/trade/TradeCommitment/v1/vocab.jsonld` |
| Modify | `releases/release2/schema/extension/trade/TradeConsideration/v1/attributes.yaml` |
| Modify | `releases/release2/schema/extension/trade/TradeConsideration/v1/context.jsonld` |
| Modify | `releases/release2/schema/extension/trade/TradeConsideration/v1/schema.json` |
| Modify | `releases/release2/schema/extension/trade/TradeConsideration/v1/vocab.jsonld` |
| Modify | `releases/release2/schema/extension/trade/TradeContract/v1/attributes.yaml` |
| Modify | `releases/release2/schema/extension/trade/TradeContract/v1/context.jsonld` |
| Modify | `releases/release2/schema/extension/trade/TradeContract/v1/schema.json` |
| Modify | `releases/release2/schema/extension/trade/TradeContract/v1/vocab.jsonld` |
| Modify | `releases/release2/schema/extension/trade/TradeOffer/v1/attributes.yaml` |
| Modify | `releases/release2/schema/extension/trade/TradeOffer/v1/context.jsonld` |
| Modify | `releases/release2/schema/extension/trade/TradeOffer/v1/schema.json` |
| Modify | `releases/release2/schema/extension/trade/TradeOffer/v1/vocab.jsonld` |
| Modify | `releases/release2/schema/extension/trade/TradePerformance/v1/attributes.yaml` |
| Modify | `releases/release2/schema/extension/trade/TradePerformance/v1/context.jsonld` |
| Modify | `releases/release2/schema/extension/trade/TradePerformance/v1/schema.json` |
| Modify | `releases/release2/schema/extension/trade/TradePerformance/v1/vocab.jsonld` |
| Modify | `releases/release2/schema/extension/trade/TradePerformanceStates/v1/states.yaml` |
| Modify | `releases/release2/schema/extension/trade/TradeProvider/v1/attributes.yaml` |
| Modify | `releases/release2/schema/extension/trade/TradeProvider/v1/context.jsonld` |
| Modify | `releases/release2/schema/extension/trade/TradeProvider/v1/schema.json` |
| Modify | `releases/release2/schema/extension/trade/TradeProvider/v1/vocab.jsonld` |
| Modify | `releases/release2/schema/extension/trade/TradeResource/v1/README.md` |
| Modify | `releases/release2/schema/extension/trade/TradeResource/v1/attributes.yaml` |
| Modify | `releases/release2/schema/extension/trade/TradeResource/v1/context.jsonld` |
| Modify | `releases/release2/schema/extension/trade/TradeResource/v1/schema.json` |
| Modify | `releases/release2/schema/extension/trade/TradeResource/v1/vocab.jsonld` |
| Add | `releases/release2/flows/trade/R2-lifecycle-rules.md` |
| Add | `releases/release2/schema/extension/trade/TradeProvider/v1/examples/{dark-store-provider,cloud-kitchen-provider}.json` |
| Add | `releases/release2/schema/extension/trade/TradeResource/v1/examples/{electronics-variant,prepared-food-resource}.json` |
| Add | `releases/release2/schema/extension/trade/TradeOffer/v1/examples/{cost-plus-delivery-offer,food-delivery-offer}.json` |
| Add | `releases/release2/schema/extension/trade/TradeContract/v1/examples/{cost-plus-contract,exchange-child-contract}.json` |
| Add | `releases/release2/schema/extension/trade/TradeCommitment/v1/examples/{promotion-allocation,food-customisation-commitment}.json` |
| Add | `releases/release2/schema/extension/trade/TradePerformance/v1/examples/{standard-delivery-performance,free-delivery-performance,food-delivery-performance,rto-performance}.json` |
| Add | `releases/release2/schema/extension/trade/TradeConsideration/v1/examples/{cost-plus-network-consideration,additional-charges-breakup}.json` |
| Add | `releases/release2/flows/trade/patterns/online-food-delivery/v1/README.md` |
| Add | `releases/release2/flows/trade/patterns/online-food-delivery/v1/pattern.yaml` |
| Add | `releases/release2/flows/trade/patterns/online-food-delivery/v1/profile.json` |
| Add | `releases/release2/flows/trade/patterns/quick-commerce/v1/README.md` |
| Add | `releases/release2/flows/trade/patterns/quick-commerce/v1/pattern.yaml` |
| Add | `releases/release2/flows/trade/patterns/quick-commerce/v1/profile.json` |
| Add | `tools/trade/validate_r2_candidate.py` |

## 3. Breaking changes and compatibility risks

| ID | Classification | Impact / required migration |
|---|---|---|
| B01 | Confirmed semantic migration | OFD prepared-food classification moves to Trade; proposed `TRC-restaurant-ordering` replaces legacy `HSC-restaurant-ordering` in R2 guidance. Actual routing and formal CRC registry enforcement not validated. |
| B02 | Commercial semantics | Cost-plus permission optional, all-inclusive default, no hybrid in same order. Strict or financially incorrect consumers may need changes. Seller-collected cost-plus markup handled separately by BAP (candidate decision). |
| B03 | Protocol behavior | BAP ACK of accepted on_confirm completes confirmation exchange; lost-ACK recovery rules documented, not runtime-tested. |
| B04 | State semantics | Contract completion across all forward performances; optional linked reverse records and new state codes. Consumers hardcoding previous states require updates. |
| B05 | Financial rules | New promotion allocation and seller vs buyer reduction rules; exact runtime arithmetic and refund execution remain gates. |
| B06 | Additive schema risk | Existing permissive schema examples pass; strict generated clients may reject new optional properties and states. |
| B07 | Protocol validation | Retry/duplicate/out-of-order rules documented, runtime not tested. |
| B08 | Shared API blocker (not implemented) | Main ion-additional.yaml uses initiator-driven reconcile/on_reconcile, contrary to role-bound BAP/BPP and reaffirmation decisions. Must revise shared contract, all dependent examples and Logistics compatibility before release. |

## 4. Validation evidence

| Check | Result |
|---|---|
| Repository tool suite | 180 tests; 638 assertions; 0 failures; 0 errors; 9 skips |
| Offline references | 328 documents; 1,257 references; pass |
| Trade connections | 70 structured flow files; 180 concrete policy references; 101 policies; 14 Trade errors; pass |
| New example fragments | 17 validated against generated schema; 0 errors |
| Negative schema checks | 4 rejected as expected |
| State transition endpoints | 51 references valid |
| Existing pack example regression | 22 assessed; all valid both before and after |
| Release manifest, scope, artifact checksums, channels, public URLs | Pass |
| Release 1 and vendored content | Unchanged against uploaded snapshot |
| Logistics structural checks | Pass: 6 patterns, 9 variants; 10 state machines, 135 states; 30 errors |
| Complete release gate | Failed: OPA executable unavailable for Rego source, unit/smoke, signed bundle checks |
| ONIX runtime, signed API messages, financial journey and cross-pattern interoperability | Not tested |

Run `python tools/trade/validate_r2_candidate.py .` (requires PyYAML, jsonschema and referencing), and `ruby tools/release/validate_release.rb releases/release2` with OPA installed. Local Git baseline recreated from archive; not verification against remote published history. Full gate log supplied separately.

## 5. Remaining implementation gates

- Correct reconciliation role direction and final bilateral acceptance in the shared API contract, not only in business guidance; update existing examples and regression-test Logistics. Current wire contract deliberately unchanged.
- Complete executable update/on_update flows and linked return/exchange/replacement, partial quantities and substitute consent; current rules and fields do not by themselves prove the entire lifecycle.
- Complete full coherent OFD and Quick Commerce examples, and replace the legacy pizza-based Storefront example with packaged retail without discarding regression evidence. Existing Storefront pizza examples are preserved and explicitly marked legacy in candidate guidance.
- Validate payment recovery, seller-collected payments, individual refund-event tracking, commission adjustment, promotion eligibility and allocation, and cross-object quantity conservation in runtime. No new common Payment event schema in this candidate.
- Resolve formal CRC registry and routing, exact error-code mapping, and policy applicability. ONIX profile capability discovery is intentionally deferred, per agreed release boundary.
- No final Ready status should be granted based on attribute validation alone.

## 6. Requirement-by-requirement evidence status

This table tracks all 50 IDs. “Existing / regression pending” means prior source coverage retained but no complete journey test in this candidate. “Partial implementation” means schema, state, profile, or documentation changes are present, not readiness.

| Requirement | Candidate status | Evidence / next gate |
|---|---|---|
| C01 | Existing / regression pending | Existing constructs retained; verify integrated flow. |
| C02 | Existing / regression pending | Existing constructs retained; verify integrated flow. |
| C03 | Partial implementation | Location availability and roles added; operating hours and serviceability existing |
| C04 | Existing / regression pending | Existing constructs retained; verify integrated flow. |
| C05 | Partial implementation | Cost-plus and breakup guidance; complete quote consistency pending |
| C06 | Partial implementation | Seller deliveryOptions and per-shipment charge; coherent quote pending |
| C07 | Partial implementation | Surge/tip subtype fields and validated fragment; runtime charge checks pending |
| C08 | Existing / regression pending | Existing constructs retained; verify integrated flow. |
| C09 | Partial implementation | Existing promotion mechanics plus allocation; full eligibility test pending |
| C10 | Existing / regression pending | Existing constructs retained; verify integrated flow. |
| C11 | Existing / regression pending | Existing constructs retained; verify integrated flow. |
| C12 | Existing / regression pending | Existing constructs retained; verify integrated flow. |
| C13 | Partial implementation | Seller-defined delivery options added; integrated checkout pending |
| C14 | Partial implementation | BPP-collected prepaid variant added; recovery and payment evidence runtime pending |
| C15 | Partial implementation | Existing COD variants retained; financial direction checks pending |
| C16 | Partial implementation | ACK completion documented; recovery runtime not proven |
| C17 | Partial implementation | Common rules and relevant extension changes; integrated validation pending. |
| C18 | Partial implementation | Shipment allocations and charges; full split fulfilment test pending |
| C19 | Partial implementation | Same-SKU allocation fragments; conservation runtime tests pending |
| C20 | Partial implementation | Delivery instructions and full-contract preview/commit protocol; address requote test pending |
| C21 | Partial implementation | Full-contract update protocol and promotion rules; complete quantity update flow pending |
| C22 | Partial implementation | Partial fulfilment preference and restricted scope rules; full QC/OFD test pending |
| C23 | Partial implementation | Failure/reattempt and RTO states; full journey pending |
| C24 | Existing / regression pending | Existing constructs retained; verify integrated flow. |
| C25 | Existing / regression pending | Existing constructs retained; verify integrated flow. |
| C26 | Existing / regression pending | Existing constructs retained; verify integrated flow. |
| C27 | Partial implementation | Refund rules documented; complete execution tests pending |
| C28 | Partial implementation | Reverse link, states and full update/return sequence added; runtime validation pending |
| C29 | Partial implementation | Linked replacement/exchange rules and attributes; full transaction sequence pending |
| C30 | Existing / regression pending | Existing constructs retained; verify integrated flow. |
| C31 | Existing / regression pending | Existing constructs retained; verify integrated flow. |
| C32 | Partial implementation | Shared role-bound reconciliation and final acceptance wire contract still unchanged |
| C33 | Partial implementation | CommercialModel and finder fee documented; full settlement flow pending |
| C34 | Partial implementation | Both collection directions documented; role-bound reconciliation pending |
| C35 | Partial implementation | Reliability rules documented; runtime/error catalogue checks pending |
| C36 | Partial implementation | Optional behavior documented; ONIX capability discovery deferred by agreement |
| C37 | Partial implementation | Recovery rules documented; full failure/ACK fixtures pending |
| C38 | Partial implementation | Allocation fields and rules; promotion arithmetic and redemption tests pending |
| C39 | Partial implementation | Financial rules documented; refund-event tracking and integrated journey pending |
| C40 | Partial implementation | CRC migration guidance; registry and routing not validated |
| SF-01 | Partial implementation | Common lifecycle rules and state additions; full retail reverse journey pending |
| ML-01 | Partial implementation | Commercial fee semantics corrected; coherent marketplace and reconciliation example pending |
| MI-01 | Partial implementation | One-provider order and internal settlement documented; complete multi-brand flow pending |
| QC-01 | Partial implementation | Reference profile and dark-store / stock attributes; complete rapid commerce flow pending |
| OFD-01 | Partial implementation | Menu fields reused and selected options fragment; full combo transaction pending |
| OFD-02 | Partial implementation | Location availability and cloud kitchen roles; full outlet refusal tests pending |
| OFD-03 | Partial implementation | OFD state machine and spine; manual acceptance, rejection and delay runtime pending |
| OFD-04 | Partial implementation | Existing preparation cancellation policy referenced; full preview/refund tests pending |
| OFD-05 | Partial implementation | OFD delivery/pickup spine and rules; full handover tests pending |
| OFD-06 | Partial implementation | Common support/remedy guidance; full missing-item/refund fixture pending |
