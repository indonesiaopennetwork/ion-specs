# Hospitality Pricing and Promotions Variant v1 walkthrough

Start with the [Event Booking happy path](../../../../../patterns/event-booking/v1/docs/01-happy-path.md). These examples show what changes from that baseline. The message links open the exact request or callback. The paths and values describe the current draft fixtures.

## SC09 · Early-bird and dynamic quote

An early-bird quote changes the price available before expiry. The fixture reaches checkout after the quoted terms expire.

[Full message sequence](scenarios/SC09.sequence.json) · [All wire payloads](../examples/early-bird-and-expired-quote/)

| Message and direction | What changes | JSON path | Sample value |
| --- | --- | --- | --- |
| [04 `on_select`](../examples/early-bird-and-expired-quote/04_on_select.json) · BPP → BAP | The Seller App identifies the quote, validity boundary, and price. | `message.contract.commitments[0].commitmentAttributes.quoteRef` | `"Q1"` |
|  |  | `message.contract.commitments[0].commitmentAttributes.quoteExpiresAt` | `"2027-02-01T14:05:00+07:00"` |
|  |  | `message.contract.consideration[0].considerationAttributes.payableMinor` | `45000000` |
| [06 `on_init`](../examples/early-bird-and-expired-quote/06_on_init.json) · BPP → BAP | The seller rejects the expired quote. The Buyer App would need a fresh price before proceeding. | `error.code` | `"BIZ_QUOTE_EXPIRED_OR_CHANGED"` |
|  |  | `error.message` | `"Early-bird quote expired; request current price"` |

## SC10 · Promotion and group price

The seller reports a promotion as a distinct price component and attributes its funding.

[Full message sequence](scenarios/SC10.sequence.json) · [All wire payloads](../examples/promotion-and-group-price/)

| Message and direction | What changes | JSON path | Sample value |
| --- | --- | --- | --- |
| [04 `on_select`](../examples/promotion-and-group-price/04_on_select.json) · BPP → BAP | The Consideration carries the discount, its funder, and the resulting amount payable. | `message.contract.consideration[0].considerationAttributes.components[1].kind` | `"DISCOUNT"` |
|  |  | `message.contract.consideration[0].considerationAttributes.components[1].amountMinor` | `4500000` |
|  |  | `message.contract.consideration[0].considerationAttributes.components[1].funderRef` | `"ORG1"` |
|  |  | `message.contract.consideration[0].considerationAttributes.payableMinor` | `40500000` |
