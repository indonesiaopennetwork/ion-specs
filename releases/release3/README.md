# ION Release 3

> **Status: DRAFT — not assigned to a release channel.**

Release 3 is the mutable forward draft derived from Release 2. It
defines the ION API additions, common attribute packs, Trade and Logistics
extensions, the executable-rules scaffold, and
pinned Beckn dependencies included in this release.

Release 3 is not assigned to a channel. Developers changing Release 2 are
responsible for manually forward-porting the equivalent change here, with
release-qualified identifiers translated to Release 3. Release 1 remains the
recommended `current` release.

## Implementation maturity

Validation and implementation maturity are separate signals. `validated` in the
manifest means the release artifacts pass their structural, reference, registry,
and connection gates; it does not by itself claim production experience.

| Area or profile | Maturity | Adoption guidance |
|---|---|---|
| Trade — Storefront | Implementation-ready | Primary Release 3 starting point; it has the most complete transaction coverage, examples, variants, and guidance. |
| Other Trade profiles | Reference | Validated reference profiles with narrower implementation coverage; adopt after establishing Storefront where applicable. |
| Logistics | Preview | Evaluation and interoperability testing only; not recommended for production use in Release 3. |

Release 3 Logistics is validation-complete, but it has not received
sufficient implementation and interoperability testing to be considered battle
ready. Normative refinements may continue while this release remains a draft.

## Release contents

### API contracts

- [`schema/core/api/v2.0.0/ion-beckn.yaml`](schema/core/api/v2.0.0/ion-beckn.yaml)
  is the ION-maintained Beckn Protocol 2.0.0 contract used by this release.
- [`schema/core/api/v2.0.0/ion-additional.yaml`](schema/core/api/v2.0.0/ion-additional.yaml)
  defines ION endpoints that are not part of the Beckn contract. Release 3 adds
  settlement reconciliation through `/reconcile` and `/on_reconcile`.
- Order grievances use Beckn's `/support` and `/on_support` endpoints. The
  `Support.supportAttributes` field carries an `IONGrievance` event.

Implementations use the two API documents above together with the applicable
standalone attribute packs.

### Common attribute packs

[`schema/common/`](schema/common/) contains nine reusable v1 packs:

- `AdministrativeArea`
- `Address`
- `BusinessRegistration`
- `Grievance`
- `IdentifiableLocation`
- `IONParticipant`
- `Payment`
- `Settlement`
- `Tax`

### Trade

[`schema/extension/trade/`](schema/extension/trade/) contains ten v1 packs:

- `TradeCommitment`
- `TradeConsideration`
- `TradeContract`
- `TradeOffer`
- `TradeParticipant`
- `TradePerformance`
- `TradePerformanceStates`
- `TradeProvider`
- `TradeResource`
- `TradeSettlement`

The shared [`flows/trade/`](../../flows/trade/) tree provides seven v1 reference patterns:
Storefront, Made-to-Order, Live Commerce, Digital Goods, Business Procurement,
Marketplace In-house, and Marketplace Listed. It also includes the
During-Transaction and Cancellation v1 variant families. Each flow declares
the schema packs, state machines, and policies it requires.

Complete Trade pattern and variant action payloads are maintained beside their
owning definitions in the shared [`flows/trade/`](../../flows/trade/) tree.
They evolve with those shared flows and are not divided by integer release;
object-level examples remain beside their owning schema packs.

Versioned external product taxonomies approved for optional Trade Resource
`categorisation[]` entries are governed by the repository-level
[shared policy registry](../../policies/README.md). Release 3 derives the
taxonomy runtime data used by its executable rules from those shared policies.

### Logistics

[`schema/extension/logistics/`](schema/extension/logistics/) contains nine v1
packs:

- `LogisticsCommitment`
- `LogisticsConsideration`
- `LogisticsContract`
- `LogisticsOffer`
- `LogisticsParticipant`
- `LogisticsPerformance`
- `LogisticsProvider`
- `LogisticsResource`
- `LogisticsTracking`

The shared [`flows/logistics/`](../../flows/logistics/) tree provides six base transaction patterns,
nine included or scoped variant families, and the shared
`LogisticsPerformanceStates` v1 execution-state registry.

### Shared errors and policies

The repository-level [`errors/`](../../errors/README.md) contains the shared
Trade and Logistics error sources and their generated combined registry. The
initial shared set was promoted from this draft, and its release-qualified
schema and flow references remain connected to Release 3.

Flows, errors, and policies have independent governance lifecycles and are not
copied into the release. Flow and error documents refer to stable `ion://policy/...`
IRIs in the shared registry published at
[`https://schema.ion.id/policies/registry.json`](https://schema.ion.id/policies/registry.json).

### Executable rules

[`rules/`](rules/) contains the Release 3 scaffold for ION-authored Rego
business rules that depend on this release's message, schema, and flow
contracts. Its stable public query is `data.ion.release3.result`. The current
vertical slice enforces one common payment condition and eight Trade conditions,
including promotion-mechanics consistency. Its generated registry and canonical
signed bundle are freshness-checked. The draft bundle and public key were
rebuilt together and passed verification plus direct integration against
the pinned ONIX revision. Broader sector rule coverage is intentionally deferred.
Operators can follow the
[`ONIX Rego integration guide`](../../docs/OPA/ONIX_Rego_Integration.md) to
load and test the draft bundle.

Executable rules are release-owned artifacts and are distinct from the shared
policy terms in root `policies/`. The area is validated for publication review:
source, metadata, registry, tests, flow regression, signed-bundle verification,
and pinned ONIX interoperability gates pass. Retrieval from the deployed public
origin remains a post-publication verification step.

### Vendored dependencies

[`schema/vendored/beckn/`](schema/vendored/beckn/) contains the complete pinned
Beckn dependency closure needed to resolve Release 3 without network access.
Dependency repositories, commits, transformations, licenses, and checksums are
recorded in [`release.yaml`](release.yaml) and [`NOTICES.md`](NOTICES.md). The
upstream provenance and ION transformations for the maintained protocol contract
are recorded under `maintainedArtifacts`; Release 3 exposes only the maintained
`schema/core/api/v2.0.0/ion-beckn.yaml` protocol URL.

## ION protocol changes

The ION-maintained Beckn contract includes these Release 3 changes from its
upstream baseline:

- corrected the `DiscoverAction.matchType` default and the `/catalog/publish`
  offer-validity examples;
- made asynchronous callback envelopes carry exactly one of `message` or
  `error`;
- added optional `Support.supportAttributes` for network-defined support data;
  and
- added `TrackingRequest` to `TrackAction`, keeping the live `Tracking` handle
  on `OnTrackAction`.

[`NOTICES.md`](NOTICES.md) records the exact provenance and modification history.

## Hospitality event ticketing

The draft [Event Booking pattern](../../flows/hospitality/patterns/event-booking/v1/README.md)
covers HSP-06 / HSC-events. Its [ticketing variants](../../flows/hospitality/variants/event-booking/README.md)
include exact seating and other admission capabilities. Seven
draft Hospitality packs and four candidate rules are included for review.

## Scope

The authoritative scope and validation state are defined by
[`release.yaml`](release.yaml). Trade, Logistics, and their common dependencies
are validated. The connected shared flows and error registry are validated by
the Release 3 gate. Executable rules are validated.
Hospitality event ticketing is a draft candidate pending validation. Finance is excluded. The
standalone core API contracts, `ion-beckn.yaml` and `ion-additional.yaml`, have completed review and
are validated for Release 3.

The contents of this directory define the release boundary. Material elsewhere
in the repository is not part of Release 3 unless a release artifact explicitly
references it, as with the shared flows, policy registry, and error registry.

## Release notes

[`RELEASE_NOTES.md`](RELEASE_NOTES.md) describes Release 3's breaking,
additive, corrective, and documentation-only changes relative to Release 1.

## Public URLs

After publication, every file maps to a permanent URL by removing the
repository-only `releases/` path segment:

```text
Repository: releases/release3/<path>
Public URL: https://schema.ion.id/release3/<path>
```

For example:

```text
https://schema.ion.id/release3/schema/extension/trade/TradeResource/v1/attributes.yaml
```

Schema `$ref` values use these absolute, release-qualified URLs. JSON-LD
semantic IRIs identify concepts and may retain their stable Beckn or NFH
namespaces; they are not retrieval dependencies.

## Directory layout

```text
release3/
  release.yaml              Release scope, state, provenance, and checksums
  RELEASE_NOTES.md          Compatibility impact and release changes
  NOTICES.md                Dependency attribution and modifications
  schema/
    core/                   ION-maintained API contracts
    common/                 Cross-sector ION attribute packs
    extension/trade/        Trade attribute packs
    extension/logistics/    Logistics attribute packs
    vendored/beckn/         Pinned Beckn dependencies and licenses
  rules/                    Rego sources, tests, data, and future bundles
```

## Validation

Run the complete Release 3 gate from the repository root:

```bash
ruby tools/release/validate_release.rb releases/release3
```

The gate verifies the pinned OPA toolchain, Rego source metadata, registry and
signed-bundle freshness, formatting and compilation, rule tests and smoke inputs,
release-tool tests, manifest, scope, shared generated registries, artifact checksums,
offline references, public-path mapping, and Trade and Logistics connections.

The publication form is expected to fail while the manifest remains a draft:

```bash
ruby tools/release/validate_release.rb --publication releases/release3
```

After the release is merged to `main` and deployed, verify the public origin:

```bash
ruby tools/release/validate_deployed_urls.rb releases/release3
```

For tooling details, see [`tools/release/README.md`](../../tools/release/README.md).

## Release policy

- [Release Architecture](../../docs/spec-governance/ION_Release_Architecture.md) defines the
  bundle structure, permanent URL scheme, and immutability rules.
- [Release Channel Policy](../../docs/spec-governance/ION_Release_Channel_Policy.md) defines
  publication into `next`, stabilization, promotion to `current`, and LTS.
