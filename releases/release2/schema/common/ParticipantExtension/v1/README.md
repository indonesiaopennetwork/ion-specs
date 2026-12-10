# ParticipantExtension v1

`ParticipantExtension` is the reusable boundary between ION-defined properties
and properties governed by an individual Network Participant. It is composed as
the optional singular `participantExtension` property of Provider, Resource, and
Offer attribute bags. The nested object must declare its own `@context` and
`@type`; all other properties are interpreted using that participant-controlled
JSON-LD context.

## Why this common schema exists

The pinned upstream Beckn
[`Attributes/2.0`](../../vendored/beckn/schemas/Attributes/2.0/attributes.yaml)
is immutable. Its description says that `@context` and `@type` must be present,
but its machine-readable shape has an empty `properties` map and an empty
`required` list. It therefore cannot enforce the JSON-LD identity required for
participant extensions.

The ION-maintained `ion-beckn.yaml` protocol contract contains a stricter
`Attributes` component, but schema packs must not depend directly on a component
embedded in the API document. This common pack therefore composes the immutable
vendored `Attributes` schema and adds only the missing `@context` and `@type`
requirements. It provides one stable, release-qualified reference shared by all
three Trade packs without modifying or copying the whole vendored schema.

## Validation boundary

ION and ordinary ONIX validation check the container and its required JSON-LD
identity only. The remaining participant properties are opaque unless ONIX is
configured explicitly for the declared participant context and type.

The pack's own `x-jsonld` metadata describes this common schema artifact. It is
not the value publishers send: each `participantExtension` instance supplies the
Network Participant's context and type.

The pack context declares the exact Beckn `Attributes/v2.0` IRI used as the
vocabulary superclass. JSON-LD keywords such as `@context` and `@type` remain
schema properties but are not ordinary vocabulary terms and therefore are
excluded from cross-file property-term parity checks.

## Changelog

| Version | Date | Summary |
|---|---|---|
| v1 | 2026-12-07 | Added the reusable participant-extension boundary. |
| v1 | 2026-12-10 | Declared the Beckn superclass term and clarified JSON-LD keyword validation. |
