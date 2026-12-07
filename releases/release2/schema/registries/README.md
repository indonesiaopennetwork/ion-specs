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
