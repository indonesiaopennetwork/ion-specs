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
| [04 `on_select`](../examples/bundle-and-optional-add-on/04_on_select.json) · BPP → BAP | The selected table produces the base quote. | `message.contract.consideration[0].considerationAttributes.breakup[0].type` | `"BASE_PRICE"` |
|  |  | `message.contract.consideration[0].considerationAttributes.totalAmount` | `4000000` |

### If the buyer chooses paid parking

The runnable SC12 sequence selects the table and included dinner. If the
buyer also selects parking, the Buyer App adds a second Commitment in
`select`. The parking line uses the advertised parking Offer and parking
Resource. The Seller App links the quoted parking component to that line
in `on_select` and includes it in the total.

| Action | JSON path | Illustrative value |
| --- | --- | --- |
| `select` | `message.contract.commitments[1].id` | `"CM2"` |
| `select` | `message.contract.commitments[1].offer.id` | `"O-PARKING"` |
| `select` | `message.contract.commitments[1].offer.resourceIds` | `["PARKING"]` |
| `select` | `message.contract.commitments[1].resources[0].resource.id` | `"PARKING"` |
| `select` | `message.contract.commitments[1].resources[0].quantity.unitQuantity` | `1` |
| `on_select` | `message.contract.consideration[0].considerationAttributes.breakup[1].commitmentId` | `"CM2"` |
