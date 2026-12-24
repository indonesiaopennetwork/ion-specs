# Release 2: Unified CRC registry and external categorisation

**Status:** Proposal for review; not normative or implemented.
**Baseline:** `main` snapshot `17df56c2bf9707f99751ff1ed24f35fe66185e0a` (Release 2 draft).

## Summary
Formalise a single governed resource CRC registry from the existing reference tables; reconcile code spelling and active/inactive semantics. Use it for resource crc, providerCategories (resource assortment) and applicableCategories (resource-level policy scope). Keep business segments as a separate existing vocabulary, not a new independent policy category list. Define explicit segment-based and attribute-based conditions only where needed. Map fashion/FASHION to TRC-fashion and electronics/ELECTRONICS to TRC-electronics; grocery/pharmacy are not one-to-one aliases and require scoped review. Do not broaden existing ratified policy scope through mechanical substitutions. Define versioned external taxonomy references (scheme, version, code, primary designation; candidate fields subject to review) for discovery/display. Do not introduce policySector without a proven distinct need. Resolve `ionResourceCategory` versus `crc` terminology. Update Entity Hierarchy document with a newcomer-oriented explanation and examples: pharmacy selling mineral water versus health goods, and Nike assortment versus specific shoe CRC; distinguish segment, CRC, policy selection and external taxonomy. Retain explicit policy IRIs for actual chosen policies.

## Current specification and gap
`TradeResource/v1/attributes.yaml` defines optional `crc` and explicitly states no normative CRC registry exists in Release 2. `TradeProvider/v1` suggested providerCategories mixes business models and resource categories. `policies/dispute/v1/trade/consumer-bpsk.yaml` uses unprefixed applicableCategories including fashion, grocery and pharmacy. `docs/ION_Entity_Hierarchy_Model.md` and `docs/ION_Resource_Categories.md` already distinguish business segments (TRD-01 etc.) from CRC (TRC-fashion etc.).

## Changes
- `docs/ION_Entity_Hierarchy_Model.md`, `docs/ION_Resource_Categories.md`
- `schema/extension/trade/TradeResource/v1`, `TradeProvider/v1`; category-linked provider attributes
- root `policies/` and registry generator; proposed CRC registry and validator in reviewed location
- examples, JSON-LD contexts and tests.

Paths beginning `schema/` or `flows/` refer to `releases/release2/`. For any accepted schema change, align authoritative attributes, generated schema, context, vocabulary, profile, examples, renderer metadata and README. Update errors and generated registries/checksums where needed.

## Compatibility and dependencies
Potentially breaking vocabulary enforcement. Adopt a migration plan with Council approval; keep legacy values readable until cutover. Root policies are shared across releases, so preserve existing ratified policy versions/IRIs and use reviewed versioning or compatibility mapping.

## Acceptance criteria and testing
- Same resource code used consistently across all three resource-scoped attributes.
- Distinguish Grocery/Pharmacy segment from resource assortment; no forced one-to-one mapping.
- Unknown/inactive code handling and legacy alias migration are explicit; no published Release 1 change.
- External taxonomy codes carry their scheme/version and do not replace CRC.
- Policy scope regression tests prove existing ratified policies are not silently narrowed or expanded.
- Entity Hierarchy and category reference documents agree and explain the model to a new reader.

## Validation status
Proposal text reviewed against uploaded snapshot only. No schema, policy, flow or executable validation changes are included in this proposal. No conformance test has been run for the proposed behavior. Implementation must run `ruby tools/release/validate_release.rb releases/release2` and the external schema validator specified in CONTRIBUTING.md, including applicable Rego tests; record actual results and omissions.

## Checklist
- [x] Scope and proposed behavior documented
- [ ] Design and compatibility reviewed
- [ ] Normative artifacts implemented and aligned
- [ ] Positive/negative examples and conformance tests added
- [ ] Validation gate passed
- [ ] MAP-TITAN simulation aligned with accepted semantics
