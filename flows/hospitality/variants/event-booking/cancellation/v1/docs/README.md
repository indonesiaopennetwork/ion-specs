# Cancellation scenarios

[Review walkthrough](01-walkthrough.md) with action changes and exact payload paths.

| Scenario | Case | Focus | Payloads |
| --- | --- | --- | --- |
| [SC25](scenarios/SC25.sequence.json) | Buyer cancellation with refund preview | Preview, consent, partial refund | [Wire examples](../examples/refund-preview/) |
| [SC26](scenarios/SC26.sequence.json) | Restricted buyer cancellation | Reject restricted request | [Wire examples](../examples/cancellation-rejected/) |
| [SC27](scenarios/SC27.sequence.json) | Partial cancellation of individual tickets | Ticket scope; retained rights | [Wire examples](../examples/partial-ticket-cancellation/) |
| [SC37](scenarios/SC37.sequence.json) | No-show and used-ticket cancellation | Unused vs redeemed; policy | [Wire examples](../examples/no-show-and-redeemed-ticket/) |
| [SC39](scenarios/SC39.sequence.json) | Cancellation competes with entry | Serialise entitlement transitions | [Wire examples](../examples/cancellation-races-with-entry/) |
| [SC40](scenarios/SC40.sequence.json) | Refund processing failure | Refund retry, no duplicate payout | [Wire examples](../examples/refund-processing-failure/) |
| [SC44](scenarios/SC44.sequence.json) | Reconciliation after partial refund | Net adjustment and settlement | [Wire examples](../examples/reconciliation-after-partial-refund/) |
