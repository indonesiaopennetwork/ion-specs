# Hospitality Bundles and Add-ons Variant v1 walkthrough

Start with the [Event Booking happy path](../../../../../patterns/event-booking/v1/docs/01-happy-path.md). These examples show what changes from that baseline. The message links open the exact request or callback. The paths and values describe the current draft fixtures.

## SC12 · Bundle and optional add-on

A table package advertises included dinner and optional parking.

[Full message sequence](scenarios/SC12.sequence.json) · [All wire payloads](../examples/bundle-and-optional-add-on/)

| Message and direction | What changes | JSON path | Sample value |
| --- | --- | --- | --- |
| [02 `on_discover`](../examples/bundle-and-optional-add-on/02_on_discover.json) · Discovery service → BAP | The Offer separates included rights and optional add-on references. | `message.catalogs[0].offers[0].offerAttributes.includedBenefits` | `["DINNER"]` |
|  |  | `message.catalogs[0].offers[0].offerAttributes.optionalAddOnRefs` | `["PARKING"]` |
| [04 `on_select`](../examples/bundle-and-optional-add-on/04_on_select.json) · BPP → BAP | The selected table produces the base quote. | `message.contract.consideration[0].considerationAttributes.components[0].kind` | `"BASE"` |
|  |  | `message.contract.consideration[0].considerationAttributes.payableMinor` | `400000000` |

**Review note.** The candidate illustrates catalogue disclosure and the base quote. It does not show a paid parking selection or an added parking charge.
