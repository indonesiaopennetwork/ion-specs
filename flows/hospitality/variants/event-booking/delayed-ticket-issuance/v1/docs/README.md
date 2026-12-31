# Delayed Ticket Issuance scenarios

[Review walkthrough](01-walkthrough.md) with action changes and exact payload paths.

| Scenario | Case | Focus | Payloads |
| --- | --- | --- | --- |
| [SC19](scenarios/SC19.sequence.json) | Delayed ticket delivery | Confirmed; issuance pending | [Wire examples](../examples/confirmed-with-tickets-pending/) |
| [SC20](scenarios/SC20.sequence.json) | Ticket generation failure | Idempotent issuance retry | [Wire examples](../examples/ticket-issuance-retry/) |
