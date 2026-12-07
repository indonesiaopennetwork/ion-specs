# Release 2 schema registries

This directory contains release-owned reference-data registries used by schema
fields and executable validation. They are part of Release 2 and become
immutable when the release is published.

## External taxonomies

[`taxonomies.yaml`](taxonomies.yaml) is the authoritative registry of external
product taxonomy versions approved for `TradeResource.categorisation[]`. Each
version has a distinct `ion://taxonomy/...` identifier and pinned provenance.

The registry is separate from the independently governed policy registry under
root `policies/`: a taxonomy identifies a classification system, not contractual
or behavioural terms. Run the taxonomy-data generator after editing it:

```bash
ruby tools/release/generate_taxonomy_runtime_data.rb --write releases/release2
```

Release 2 validates that a supplied `taxonomyRef` is approved. It does not yet
vendor complete taxonomy datasets or validate membership of individual category
codes.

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
