# Hospitality Experience Booking Pattern v1

This draft pattern follows a buyer booking admission to a scheduled experience.
The first reference example is SC01, a general-admission festival booking for
three attendees. The [Event Ticketing variant](../../../variants/event-ticketing/v1/README.md)
covers changes to this journey.

## API sequence

```text
BPP -> catalog/publish -> Catalogue Service
BAP -> discover -> Discovery Service -> on_discover
BAP -> select -> BPP -> on_select
BAP -> init -> BPP -> on_init
BAP -> confirm -> BPP -> on_confirm
BAP -> status -> BPP -> on_status
```

The seller quotes the requested quantity, holds capacity at checkout, then
confirms the booking after verifying payment. Each admission is represented by
its own ticket in the example.

- [Machine-readable sequence](pattern.yaml) and [profile](profile.json)
- [Happy-path walkthrough](docs/01-happy-path.md) and [wire examples](examples/)
- [Release 3 Hospitality schema packs](../../../../../releases/release3/schema/extension/hospitality/)
