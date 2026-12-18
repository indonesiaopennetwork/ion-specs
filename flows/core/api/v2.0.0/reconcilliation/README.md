# Release 2 reconciliation sequences

These examples show the two alternative initiation sequences for one settlement
reconciliation exchange. They are alternatives, not simultaneous executions.
Each JSON file is one complete wire message and is independently validated
against the Release 2 API contracts.

Endpoint ownership remains fixed regardless of which party initiates:

- the BAP sends `reconcile` and receives `on_reconcile`;
- the BPP sends `on_reconcile` and receives `reconcile`.

## BAP-initiated sequence

1. [`bap-initiated/01-reconcile-propose.json`](bap-initiated/01-reconcile-propose.json) — BAP sends `reconcile` with `phase: PROPOSE`.
2. [`bap-initiated/02-on-reconcile-respond.json`](bap-initiated/02-on-reconcile-respond.json) — BPP sends `on_reconcile` with `phase: RESPOND` and references the proposal.
3. [`bap-initiated/03-reconcile-final.json`](bap-initiated/03-reconcile-final.json) — BAP sends `reconcile` with `phase: FINAL` and references the response.

## BPP-initiated sequence

1. [`bpp-initiated/01-on-reconcile-propose.json`](bpp-initiated/01-on-reconcile-propose.json) — BPP sends `on_reconcile` with `phase: PROPOSE`.
2. [`bpp-initiated/02-reconcile-respond.json`](bpp-initiated/02-reconcile-respond.json) — BAP sends `reconcile` with `phase: RESPOND` and references the proposal.
3. [`bpp-initiated/03-on-reconcile-final.json`](bpp-initiated/03-on-reconcile-final.json) — BPP sends `on_reconcile` with `phase: FINAL` and references the response.

Within each sequence, all messages retain the same `transactionId`. Every
logical message has a distinct `messageId`, and each `RESPOND` or `FINAL`
message identifies its predecessor through `inReplyToMessageId`. Matching
figures become final only in the `FINAL` message.

The sibling `reconcile-request.json` and `on-reconcile-response.json` examples
show a mixed reconciliation response and proposal; they are not the ordered
sequence documented here.
