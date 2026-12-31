# Hospitality Bundles and Add-ons Variant v1 walkthrough

Start with the [Event Booking happy path](../../../../../patterns/event-booking/v1/docs/01-happy-path.md). These examples show what changes from that baseline. The message links open the exact request or callback. The paths and values describe the current draft fixtures.

## SC12 · Bundle and optional add-on

A table package includes dinner. Optional parking is a separate add-on in the scenario design.

[Full message sequence](scenarios/SC12.sequence.json) · [All wire payloads](../examples/bundle-and-optional-add-on/)

| Message and direction | What changes | JSON path | Sample value |
| --- | --- | --- | --- |
| [02 `on_discover`](../examples/bundle-and-optional-add-on/02_on_discover.json) · Discovery service → BAP | The package Offer links the event and the included dinner. | `message.catalogs[0].offers[0].resourceIds` | `["EV-SC05", "DINNER"]` |
|  | Dinner is independently described in the catalogue. | `message.catalogs[0].resources[1].descriptor.name` | `"Dinner included with the table"` |
|  | The add-on type identifies optional parking as an Offer. | `message.catalogs[0].offers[0].addOns[0].type` | `"Offer"` |
|  | Optional parking has its own offer ID. | `message.catalogs[0].offers[0].addOns[0].id` | `"O-PARKING"` |
|  | The parking Offer links the separately described parking pass. | `message.catalogs[0].offers[0].addOns[0].resourceIds` | `["PARKING"]` |
| [03 `select`](../examples/bundle-and-optional-add-on/03_select.json) · BAP → BPP | The buyer requests the package, which includes eight meals for the selected table. | `message.contract.commitments[0].resources[1].quantity.unitQuantity` | `8` |
| [04 `on_select`](../examples/bundle-and-optional-add-on/04_on_select.json) · BPP → BAP | The selected table produces the base quote. | `message.contract.consideration[0].considerationAttributes.components[0].kind` | `"BASE"` |
|  |  | `message.contract.consideration[0].considerationAttributes.payableMinor` | `400000000` |

**Optional parking.** The buyer sees the parking Offer in discovery and
selects the table package alone. This sequence quotes the table and included
dinner. A separate scenario can exercise choosing parking and its charge.
