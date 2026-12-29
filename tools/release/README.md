# Release tooling

This directory contains repository-level definitions and validation tooling for
permanent integer releases. It is not copied into individual release bundles.

## Files

- `release-manifest.schema.json` defines the machine-readable `release.yaml`
  contract, including vendored dependencies and ION-maintained artifacts that
  preserve upstream provenance plus explicit transformations, and separates
  validation status from implementation maturity and primary-profile guidance.
  Manifest schema v1 retains the published Release 1 contract; v2 adds the
  release-owned `rules` content area used by Release 2 and later releases.
- `channels.schema.json` and `validate_channels.rb` define and validate the
  repository channel state, require channelled releases to be published, prevent
  a release from occupying multiple channels, and verify the `next`
  stabilization dates.
- `release1-path-map.json` records approved mechanical source-to-target paths for
  the primary API files, Trade packs, and the common packs directly referenced by
  Trade.
- `release1-logistics-path-map.json` records the approved paths for migrating the
  Logistics packs from the separately checked-out legacy ION repository. It also
  pins the source repository and revision used for the migration.
- `release1-logistics-error-map.yaml` records the included or deferred
  disposition of every error in the pinned legacy Logistics source.
- `validate_manifest.rb` validates cross-field rules that JSON Schema cannot fully
  express, including agreement between `release`, `name`, and `publicBaseUrl`.
- `validate_path_map.rb` verifies mapping uniqueness, the required pre- or
  post-migration locations, target containment, and exact
  repository-to-public-URL correspondence.
- `plan_vendoring.rb` performs network-based dependency discovery and writes a
  review-only `status: proposed` plan outside the release directory. It does not
  vendor files or rewrite release references.
- `approve_vendoring_plan.rb` records an explicit maintainer decision on a clean,
  checksum-pinned proposal.
- `apply_vendoring_plan.rb` re-fetches and verifies every approved file, previews
  changes by default, and writes only when passed `--apply`.
- `validate_offline_refs.rb` maps Release 1 public URLs back to the release tree
  and verifies that every active `$ref`, including its JSON Pointer, resolves
  without network access.
- `stage_schema_validator_tree.rb` copies the release schema to a temporary tree
  and rewrites release-qualified `$ref` values to local `file:` references. Use
  it with the external schema v2 validator while draft-only public URLs are not
  yet deployed. It also creates an `extended-schemas/TypeName/attributes.yaml`
  index for validating pack examples; it never changes the normative release
  tree.
- `validate_public_urls.rb` checks that every release-qualified public document
  URL in release YAML, JSON, JSON-LD, and Markdown maps to an existing file or
  directory in that release.
- `validate_deployed_urls.rb` performs the post-merge live-origin check for every
  non-hidden file in a release tree. It requires HTTP 200, the expected media
  type, and byte-for-byte SHA-256 agreement with the checked-out file. The GitHub
  workflow runs it after pushes to `main`, with bounded retries for origin
  propagation; pull requests continue to use deterministic offline checks.
- `finalize_vendoring_manifest.rb` records upstream and released checksums only
  after the offline graph passes; it rejects transformed protocol files and
  previews changes unless passed `--apply`.
- `sync_schema_pack_jsonld.rb` synchronizes a pack's JSON-LD classes and properties
  with its authoritative `attributes.yaml`, preserving explicit external term
  mappings such as `beckn:geo` and leaving a property defined only in a scoped
  `@context` (for example `commission.type`) out of the top level; it is
  dry-run by default.
- `generate_schema_pack_json.rb` deterministically derives a pack's standalone
  `schema.json` from authoritative `attributes.yaml` components and rewrites
  local component references to JSON Schema `$defs`.
- `generate_release_runtime_data.rb` validates shared TAXONOMY and TAG policies,
  then deterministically derives the release's Rego runtime data used for
  taxonomy and tag validation.
- `validate_trade_connections.rb` checks Trade flow targets, concrete references
  against the shared root policy registry, policy registry uniqueness, and the
  generated Trade error view.
- `validate_logistics_performance_states.rb` validates the Logistics state-machine
  registry, including graph reachability, terminal outcomes, schema requirement
  pointers, typed guards and effects, and Logistics flow references.
- `validate_logistics_connections.rb` validates the six Logistics pattern and
  nine included/scoped variant profiles, protocol actions, schema-pack targets,
  concrete policy IRIs, state-machine fragments, and published flow-ID owners.
- `validate_logistics_errors.rb` validates Logistics error codes, callbacks,
  exact schema pointers, flow and policy targets, generated-registry equality,
  and the complete included/deferred migration map. Pass `--source-root` to
  compare the map with the separately checked-out pinned legacy source.
- `generate_error_registry.rb` deterministically generates or checks the shared
  root Beckn protocol, Trade, and Logistics error registry. It requires the
  Beckn catalogue to match the active draft's `ErrorCode` enum exactly and
  validates sector `protocol_code` mappings against that catalogue. Passing a
  schema v1 release path is retained only for validating immutable Release 1.
  The shared policy registry is maintained by
  `tools/policies/generate_registry.rb`.
- `record_artifact_checksums.rb` records or checks vendored artifact checksums
  while a release is a draft, refreshes maintained-artifact released checksums,
  and records the complete normative artifact inventory once it is published.
- `validate_release_scope.rb` ensures validated content is present and excluded
  content is absent from a release directory, including the versioned `rules/`
  area for manifest schema v2, and rejects release-local errors in v2 releases.
- `validate_artifact_checksums.rb` verifies every vendored draft artifact, and
  every artifact in a published release, against the manifest. Published v1
  roots are `schema/`, `flows/`, and `errors/`; v2 inventories `schema/` and
  `rules/`, with shared flows and errors outside the release checksums.
  Draft manifests reject checksum entries for ION-authored files.
- `validate_release_immutability.rb` rejects changes to any release whose
  manifest is already `published`.
- `validate_release_tag.rb` verifies the post-merge annotated `releaseN` tag,
  its expected publication commit, and the tagged immutable release directory.
- `validate_release.rb` is the complete local and CI entry point.
  Its Rego scaffold regression evaluates shared root flow examples against the
  targeted release rules.
- `create_release.rb` safely copies a published release into the next integer
  draft, rewrites release URLs, Rego package paths, and release-local rule IDs,
  records the draft's vendored checksums, and clears publication-only metadata.
  It does not rewrite shared flows or errors; their release-qualified references
  advance only when that shared artifact changes. Copied Rego bundles are
  removed because their signatures become invalid; build a fresh bundle after
  creation. The command is dry-run-only unless `--write` is supplied.

After creating a draft that contains executable rules, regenerate the rule
registry and build a freshly signed development bundle before running the
complete gate:

```bash
ruby tools/rego/generate_registry.rb --write releases/release3
ruby tools/rego/build_bundle.rb --write --ephemeral-sign releases/release3
ruby tools/release/validate_release.rb releases/release3
```

## Run the complete Release 1 gate

From the repository root:

```bash
ruby tools/release/validate_release.rb releases/release1
```

This is the same command used by `.github/workflows/release-validation.yml`.
The workflow runs automatically for relevant pull requests and changes on
`main`, and it supports manual `workflow_dispatch` runs.

To include the manifest requirements for publishing a draft into a channel:

```bash
ruby tools/release/validate_release.rb --publication releases/release1
```

The publication form is expected to fail while the manifest is a draft.
When a manifest already has `status: published`, the complete gate enables
publication mode automatically and requires `releases/channels.yaml` to assign
that release to exactly one valid channel. The explicit flag remains useful for
testing a proposed publication state.

## Validate a manifest

```bash
ruby tools/release/validate_manifest.rb releases/release1/release.yaml
ruby tools/release/validate_path_map.rb --require-targets tools/release/release1-path-map.json
```

Before applying a migration, use `--require-sources`. After applying it, use
`--require-targets`. Source validation is the default for compatibility with the
Phase 1 workflow.

The Logistics migration reads from a separate legacy checkout, so pass its root
explicitly when validating source paths:

```bash
ruby tools/release/validate_path_map.rb --require-sources --source-root ../ion-specs-ion-launch tools/release/release1-logistics-path-map.json
```

Once all mapped Logistics targets have been created, validate them against this
repository without `--source-root`:

```bash
ruby tools/release/validate_path_map.rb --require-targets tools/release/release1-logistics-path-map.json
```

After merging release changes to `main`, verify that the public origin serves
the entire checked-out tree with matching bytes and media types:

```bash
ruby tools/release/validate_deployed_urls.rb releases/release1
```

Create an annotated tag at the merged publication commit and verify the full
repository snapshot before protecting the tag:

```bash
git tag -a releaseN -m "ION spec Release N" <publication-commit>
ruby tools/release/validate_release_tag.rb --expected-commit <publication-commit> releases/releaseN
git push origin releaseN
```

The tag preserves the exact shared `flows/`, `policies/`, and `errors/` trees
used when the release was published. The release-tag workflow repeats this
check when the tag is pushed.

For a preview origin that mirrors the same path layout, pass its release root
URL explicitly with `--base-url`.

Commands that publish a draft into `next`, deploy it, or otherwise treat it as
permanent must use the publication gate:

```bash
ruby tools/release/validate_manifest.rb --require-published releases/release1/release.yaml
```

This command intentionally fails for a draft release, even when the draft manifest
is otherwise structurally valid.

## Run tests

```bash
ruby tools/release/tests/validate_manifest_test.rb
ruby tools/release/tests/validate_path_map_test.rb
ruby tools/release/tests/plan_vendoring_test.rb
ruby tools/release/tests/apply_vendoring_plan_test.rb
ruby tools/release/tests/finalize_vendoring_manifest_test.rb
ruby tools/release/tests/validate_offline_refs_test.rb
ruby tools/release/tests/validate_public_urls_test.rb
ruby tools/release/tests/validate_deployed_urls_test.rb
ruby tools/release/tests/validate_artifact_checksums_test.rb
ruby tools/release/tests/validate_release_scope_test.rb
ruby tools/release/tests/validate_release_immutability_test.rb
ruby tools/release/tests/validate_release_tag_test.rb
ruby tools/release/tests/generate_error_registry_test.rb
ruby tools/release/tests/validate_logistics_performance_states_test.rb
ruby tools/release/tests/validate_logistics_connections_test.rb
ruby tools/release/tests/validate_logistics_errors_test.rb
ruby tools/policies/tests/generate_registry_test.rb
```

## Propose vendored dependencies

```bash
ruby tools/release/plan_vendoring.rb
```

The default output is `tools/release/release1-vendoring-plan.json`. The command
derives direct versions from existing Release 1 `$ref` values, recursively follows
transitive registry references, compares registry bytes with files at immutable
official GitHub commits, and reports provenance conflicts as blocking issues.

The planner refuses to write its output anywhere under `releases/release1/`.
Reviewing and approving the proposal is required before the apply command will
run.

To propose current upstream branch heads, pinning the commits observed during
planning:

```bash
ruby tools/release/plan_vendoring.rb --protocol-selection latest
```

After explicit maintainer review, record the decision with:

```bash
ruby tools/release/approve_vendoring_plan.rb --decision "Use latest upstream snapshots"
```

Preview the approved migration, then apply the same checksum-gated plan:

```bash
ruby tools/release/apply_vendoring_plan.rb
ruby tools/release/apply_vendoring_plan.rb --apply
```

The apply command rewrites only `$ref` lines. Descriptive and semantic IRIs are
left unchanged. The Phase 4 Release 1 plan also replaced four known unresolved
internal references in a legacy candidate before the standalone artifact model
was finalized.

Verify the resulting dependency graph offline:

```bash
ruby tools/release/validate_offline_refs.rb releases/release1
```

After that succeeds, preview and record the vendoring result in the manifest:

```bash
ruby tools/release/finalize_vendoring_manifest.rb
ruby tools/release/finalize_vendoring_manifest.rb --apply
```

The canonical Release 1 manifest is `releases/release1/release.yaml`. The YAML
file under `tests/fixtures/` is test data and is not a release manifest.
