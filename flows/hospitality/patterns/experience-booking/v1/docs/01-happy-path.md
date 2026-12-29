# Book three general-admission tickets

The Nusantara Music Festival seller publishes an event and a general-admission
offer. A buyer selects three admissions for one session and receives three
individual tickets after confirmation. The sample uses a synthetic Rp450,000
purchase.

| Action | What the message adds | Example |
| --- | --- | --- |
| `catalog/publish` | Seller publishes the event Resource, admission Offer and catalogue provider. | [publish](../examples/catalog_publish.json) |
| `discover` | Buyer looks for Events & Experiences resources. | [request](../examples/discover.json) |
| `on_discover` | Discovery Service returns the event, session and terms. | [callback](../examples/on_discover.json) |
| `select` | Buyer requests three admissions for session `S1` against offer `O1`. | [request](../examples/select.json) |
| `on_select` | Seller proposes an allocation and quote `Q1`, with a price and expiry. Capacity is not yet held. | [callback](../examples/on_select.json) |
| `init` | Buyer carries the quote into checkout and supplies payment intent. | [request](../examples/init.json) |
| `on_init` | Seller holds all three admissions and sends the contract ID, expiry and offered policy snapshots. | [callback](../examples/on_init.json) |
| `confirm` | Buyer submits the accepted policies and payment evidence against the held booking. | [request](../examples/confirm.json) |
| `on_confirm` | Seller verifies payment, commits capacity and issues tickets `T1`, `T2` and `T3`. | [callback](../examples/on_confirm.json) |
| `status` | Buyer looks up the contract ID. | [request](../examples/status.json) |
| `on_status` | Seller returns the authoritative booking and ticket status. | [callback](../examples/on_status.json) |
