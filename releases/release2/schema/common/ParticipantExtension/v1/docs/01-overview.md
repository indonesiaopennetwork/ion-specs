# ParticipantExtension v1 overview

Participant-defined properties need a clear boundary so they cannot be confused
with ION-defined fields in `providerAttributes`, `resourceAttributes`, or
`offerAttributes`. This common schema provides that boundary as one nested
`Attributes` object with a participant-controlled JSON-LD `@context` and
`@type`.

Normal ONIX processing validates the container but treats the participant's
remaining properties as opaque. A deployment may configure an additional schema
for a known participant context and type when it needs stronger validation.
