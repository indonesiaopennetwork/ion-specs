# ION policy terms

This repository-level registry contains shared policy terms, including external
taxonomy registrations, seven draft TAG terms, and four draft settlement terms.
Policies are governed independently of integer specification releases. The
source YAML documents are authoritative;
[`registry.json`](registry.json) is their deterministic shared index.

The Logistics terms remain `draft`. Their presence in the registry makes their
identifiers reviewable and resolvable; it does not represent Council
ratification or assign an effective date.

Policy IRIs such as `ion://policy/...` are stable semantic identifiers. Policy
documents are published at stable root URLs such as
`https://schema.ion.id/policies/return/v1/standard-7d-sellerpays.yaml`; document
URLs and semantic IRIs serve different purposes.

The registry's `_scheme` retains the established dot-style policy convention.
`_alternateSchemes` records category-specific exceptions without replacing that
primary convention; TAXONOMY terms use `ion://policy/taxonomy/{taxonomy-version}`.

Ratified policy versions remain stable. Additions, replacements, and
deprecations use the policy document's own version and lifecycle fields rather
than an integer release number. Existing releases therefore continue to refer to
the same semantic IRIs while the policy registry evolves under Council policy
governance.

External taxonomy registrations live under [`taxonomy/v1/`](taxonomy/v1/) and
use identifiers such as
`ion://policy/taxonomy/shopify-product-2026-08`. Their source provenance and
approval status are shared across integer releases. Resource categorisation
paths remain descriptive text; taxonomy category codes are authoritative.

The TAG terms under [`tag/v1/`](tag/v1/) are draft seller-attested discovery
claims. Their registration makes the IRIs and maximum validity periods usable
by the draft Release 2 contract; it does not imply that ION verified a seller's
claim. The `best-seller` draft compares products within the same Resource `crc`.
External taxonomy categorisation is governed separately by TAXONOMY terms and
does not change the comparison scope of this TAG policy version.

The settlement terms under [`settlement/v1/`](settlement/v1/) define only when
payment to the seller falls due. Their `settlementBasis` and
`settlementWindow` values are published in the registry for comparison with
the inline Trade Offer settlement terms; they do not define the payment rail or
movement of funds.

For new Trade policy versions, category-specific applicability is expressed as
`applicableCrcs`, using the same `TRC-*` codes carried by
`TradeResource.resourceAttributes.crc`. Omitting `applicableCrcs` means the
policy has no CRC restriction. The generated registry preserves this field.
The older `applicableCategories` metadata remains on already-ratified policies
for compatibility; publishers do not need to copy those legacy slugs into a
separate product or provider field.

Regenerate and check the registry from the repository root with:

```bash
ruby tools/policies/generate_registry.rb --write
ruby tools/policies/generate_registry.rb
```
