# ION flows

This root tree is the canonical source for ION transaction flows. Flows evolve
independently of integer specification releases: new work normally adds
patterns or variants, and existing flows may be refined as implementation
experience grows.

[`trade/`](trade/) contains Trade patterns and variants. [`logistics/`](logistics/)
contains Logistics patterns, variants, and the shared performance-state
registry. [`hospitality/`](hospitality/README.md) contains the draft Experience Booking
pattern and Event Ticketing variant for Release 3. Flow definitions identify the schema packs and policies needed for
validation; the repository release gate validates the current flows against the
active draft release.

Complete action and response payloads are stored with their owning flow in its
`vN/examples/` directory. Examples use the latest applicable schema version, or
the last version in which they changed, and are not divided by integer release.
Core API examples without an owning sector flow live under [`core/`](core/).

Current flow documents are published below `https://schema.ion.id/flows/`.
Consumers that need the exact flows used when an integer release was published
must use the matching annotated Git tag, such as `release1` or `release2`. The
tag snapshots the entire repository, including root flows and their examples,
policies, errors, tooling, and the immutable release directory.

Manifest schema v1 releases may contain historical release-local flow copies.
Those published directories remain immutable. Manifest schema v2 releases must
not copy flows into their release directory.

Validate the current shared flows against Release 2 from the repository root:

```bash
ruby tools/release/validate_release.rb releases/release2
```
