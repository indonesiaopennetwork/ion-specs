# Release 2 schema registries

This directory contains Release 2 compatibility registries used by schema
fields and executable validation. Release-owned files here become immutable
when the release is published.

## External taxonomies

External product taxonomy versions approved for
`TradeResource.categorisation[]` are governed by the independently versioned
policy sources under root `policies/taxonomy/`. Each version has a distinct
`ion://policy/taxonomy/...` identifier and pinned provenance. Regenerate the
release's policy-derived runtime data after editing a taxonomy policy:

```bash
ruby tools/release/generate_release_runtime_data.rb --write releases/release2
```

Release 2 validates that a supplied `taxonomyRef` is approved.

## Policy CRC applicability

[`policy-applicability.yaml`](policy-applicability.yaml) translates the legacy
`applicableCategories` metadata of ratified policies used by Release 2 Trade
into the existing `TradeResource.resourceAttributes.crc` vocabulary. This is a
release-owned compatibility overlay: it does not modify ratified policy terms
and does not add a `policySector` field to Resource or Provider payloads.

When both a Resource `crc` and a referenced policy's `applicableCrcs` are
present, a consumer can compare them directly. A match establishes only the
coarse category gate; all other policy conditions still apply. A mismatch, or
a missing optional Resource `crc`, is advisory in Release 2 and must not cause
rejection. Policies absent from this registry have no Release 2 CRC restriction.

Validate this registry with:

```bash
ruby tools/release/validate_policy_applicability.rb releases/release2
```
