# ION Network Specification

[ION](https://ion.id) is an open digital-commerce network for Indonesia.

The ION Network Specification defines the technical contracts for participating
in the network and is based on Beckn Protocol 2.0.0.

If you are new to the repository, read the [repo structure](./repo-structure.md) to understand the way its structured.

## Notice
The vendored beckn.yaml has now been replaced by a ion-beckn.yaml. This requires a config change and ONIX will fail without it. Please refer to this [note for details](./docs/developer-reference/decision-log/ion-beckn-yaml-vs-beckn-yaml.md).

## Releases

| Lifecycle position | Release | Current state |
|---|---|---|
| LTS | None | No releases are currently under long-term support. |
| Current | [Release 1](releases/release1/README.md) | Published, immutable, and recommended for new Storefront implementations. |
| Next | None | No release is currently undergoing channel stabilization. |
| Active draft | [Release 2](releases/release2/README.md) | Mutable development release; not assigned to a channel. |
| Forward draft | [Release 3](releases/release3/README.md) | Mutable future release kept aligned manually with Release 2 changes. |

### Release 1 (`current`)

The recommended production release. Start with the Storefront Trade profile;
Logistics remains preview maturity.

- [Overview and validation](releases/release1/README.md)
- [Manifest and checksums](releases/release1/release.yaml)
- [Errata](docs/releases/release1/release1_errata.md)

### Release 2 (`draft`)

The active mutable development release. Its premature publication was retracted
before announcement, and its contents and public paths remain unsupported until
publication.

- [Overview and validation](releases/release2/README.md)
- [Release notes](releases/release2/RELEASE_NOTES.md)
- [Manifest and checksums](releases/release2/release.yaml)
- [Errata](docs/releases/release2/release2_errata.md)

### Release 3 (`forward draft`)

The mutable future release. Developers who change Release 2 are responsible for
manually forward-porting the equivalent change to Release 3 in the same pull
request. Its contents and public paths are unsupported until publication.

- [Draft overview and validation](releases/release3/README.md)
- [Draft release notes](releases/release3/RELEASE_NOTES.md)
- [Draft manifest](releases/release3/release.yaml)

## Repository structure

```text
policies/                         Shared policy sources and registry
errors/                           Shared error sources and registry
flows/                            Shared flows and full-action examples
  core/                           Core API wire examples
  trade/                          Trade flows and colocated examples
  logistics/                      Logistics flows and colocated examples

releases/
  release1/                    Published, immutable, current
    schema/                    API, common, Trade, Logistics, and dependencies
    flows/                     Release 1 flow snapshot
    errors/                    Release 1 error snapshot
  release2/                    Active mutable draft
    schema/                    API, packs, and vendored dependencies
    rules/                     Release-owned executable rules
  release3/                    Mutable forward draft
    schema/                    Draft API, packs, and vendored dependencies
    rules/                     Draft executable rules

docs/                          Architecture and contributor documentation
tools/release/                 Release construction and validation tools
```

Each draft release is developed within its own `releases/releaseN/` directory.
Once published, that directory is permanent and immutable. Schema document
references use release-qualified public URLs such as:

```text
https://schema.ion.id/release1/schema/extension/trade/TradeResource/v1/attributes.yaml
https://schema.ion.id/release1/schema/vendored/beckn/schemas/RetailResource/2.1/attributes.yaml
```

These URLs mirror repository paths below `releases/`; the repository-only
top-level `releases/` segment is omitted from the public URL. JSON-LD semantic
IRIs may continue to use their stable vocabulary namespaces; they are not
dependency locations.

Policy documents use their independent root namespace, for example
`https://schema.ion.id/policies/return/v1/standard-7d-sellerpays.yaml`.

Complete action payloads live with their owning shared flow under
`flows/<sector>/.../vN/examples/`. Core API payloads that are not owned by a
sector flow live under [`flows/core/`](flows/core/). These examples use the
latest applicable schema version, or the last version in which they changed,
and are not divided by integer release. A release tag preserves the exact
examples that accompanied a published release. Object-level examples remain
with their owning schema packs.

## Documentation

| Document | What it covers |
|---|---|
| [Release Architecture](docs/spec-governance/ION_Release_Architecture.md) | How specifications are packaged into immutable releases, addressed through public URLs, and kept independently verifiable. |
| [Release Channel Policy](docs/spec-governance/ION_Release_Channel_Policy.md) | How releases enter `next` or the inaugural `current` exception, advance through channels, and receive guaranteed LTS after leaving `current`. |
| [Entity Hierarchy Model](docs/developer-reference/ION_Entity_Hierarchy_Model.md) | How participants, roles, sectors, and business classifications fit together across ION. |
| [Resource Categories](docs/developer-reference/ION_Resource_Categories.md) | The draft cross-sector taxonomy and machine-readable codes used to classify products and services. |
| [Transport and HTTP Signing](docs/developer-reference/ION_Transport_and_Signing.md) | The request/callback model, HTTP signatures, acknowledgements, and transport-level errors. |
| [Rego Documentation](docs/OPA/README.md) | Executable-rule architecture, authoring conventions, and ONIX bundle configuration. |
| [Bu Sari Joins ION](docs/developer-reference/ION_Bu_Sari_Wizard.md) | A plain-language walkthrough of the network for business owners, product teams, regulators, and other non-protocol readers. |
| [Bu Sari's Complete ION Journey](docs/developer-reference/ION_Bu_Sari_Complete_Journey.md) | The developer companion, with API calls, JSON payloads, and field-level details for an end-to-end seller journey. |

## Contributing

Read [`CONTRIBUTING.md`](CONTRIBUTING.md), the
[`ION Schema Style Guide`](docs/spec-governance/ION_Schema_Style_Guide.md), and the
[`ION Schema Design Guide`](docs/spec-governance/ION_Schema_Design_Guide.md). Treat published
schema names, properties, JSON-LD IRIs, policy IRIs, and error codes as public
interfaces.

Architecture and migration decisions are documented in:

- [`docs/spec-governance/ION_Release_Architecture.md`](docs/spec-governance/ION_Release_Architecture.md)
- [`docs/temp/ION_Release1_Migration_Inventory.md`](docs/temp/ION_Release1_Migration_Inventory.md)

## License

ION-owned repository content is covered by [`LICENSE.md`](LICENSE.md). Vendored
dependencies retain their upstream licenses and attribution under each release's
`schema/vendored/` directory and `NOTICES.md`.
