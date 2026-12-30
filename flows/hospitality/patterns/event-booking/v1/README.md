# Hospitality Event Booking Pattern v1

This draft Release 3 pattern covers admission to an event under business
category `HSP-06` and catalogue resource category `HSC-events`. SC01 shows a
buyer booking three general-admission tickets.

The Buyer App discovers an event, selects an offer, and requests a hold at
`init`. The Seller App holds capacity, verifies payment at confirmation, and
returns tickets. Status retrieves the booking and ticket state.

- [Pattern definition](pattern.yaml) and [profile](profile.json)
- [Happy path](docs/01-happy-path.md) and [wire examples](examples/)
- [Scenario guide and trace](docs/README.md)
- [Variant index](../../../variants/event-booking/README.md)
- [Release 3 Hospitality packs](../../../../../releases/release3/schema/extension/hospitality/)
