# Release 3 core API scope

The Release 3 core API contracts are `api/v2.0.0/ion-beckn.yaml`, the ION-maintained
Beckn Protocol contract, and `api/v2.0.0/ion-additional.yaml`, which contains
ION endpoints that Beckn does not define. The additional reconciliation contract has changed in this R2 candidate; reviewer validation remains pending.

| File | What it is |
|---|---|
| [`api/v2.0.0/ion-beckn.yaml`](api/v2.0.0/ion-beckn.yaml) | OpenAPI 3.1.1: the Beckn Protocol v2.0.0 contract maintained by ION |
| [`api/v2.0.0/ion-additional.yaml`](api/v2.0.0/ion-additional.yaml) | OpenAPI 3.1.1: every ION endpoint that Beckn does not define. New ION endpoints are added to this file |

`ion-beckn.yaml` was initially copied without changes from Beckn's
`api/v2.0.0/beckn.yaml` at commit
`df1ade0c6610d4160968177a706f32df680e4758` (upstream SHA-256
`5afc7586ef1fbc378ea6abb139292dbe85750e4c5ea1a2fd410a40479aadc0f0`). It is
now ION-maintained so protocol fixes need not wait for a new upstream release.
ION corrected `DiscoverAction.matchType.default` from `any` to the permitted enum
value `ANY` and corrected the `/catalog/publish` example's offer validity dates
to RFC 3339 date-time values. ION then integrated the `beckn.yaml` changes
proposed in Beckn PR #202, making asynchronous callback envelopes carry exactly
one of `message` or `error`. ION then added the optional
`Support.supportAttributes` slot proposed in Beckn PR #204, so `/support` and
`/on_support` can carry network-defined attributes. The digest wire identifier
is `BLAKE-512`, matching ONIX 1.9.0. The unmodified vendored file is retained temporarily
for consumers of the old URL. New references, including those in
`ion-additional.yaml`, use the core contract. Validate the two core contracts
together:

```text
https://schema.ion.id/release3/schema/core/api/v2.0.0/ion-beckn.yaml
https://schema.ion.id/release3/schema/core/api/v2.0.0/ion-additional.yaml
```

## Endpoints in `ion-additional.yaml`

| Endpoint | Sender | Receiver | Message |
|---|---|---|---|
| `/reconcile` | BAP | BPP | ReconcileAction |
| `/on_reconcile` | BPP | BAP | OnReconcileAction or AsyncError |

## Settlement reconciliation

Either party may initiate. Endpoint ownership never changes. Authenticate sender/receiver against the actual BAP/BPP IDs in context. A BPP initiating `on_reconcile` uses standard Beckn signature; a BPP responding or reaffirming a preceding `reconcile` uses the chained callback signature. BAP uses standard request signature. Synchronous ACK confirms authenticated receipt only.

| Initiator | Proposal | Response | Final reaffirmation |
|---|---|---|---|
| BAP | reconcile PROPOSE | on_reconcile RESPOND | reconcile FINAL |
| BPP | on_reconcile PROPOSE | reconcile RESPOND | on_reconcile FINAL |

Each message states `phase`, `initiatedBy`, `orderDate` (original creation date, Asia/Jakarta), `settlementDate` (run date), `reconciliationStatus`, `contracts` and `settlementSummary`. Each included settlement's `orderDate` MUST match batch orderDate. One batch per BAP/BPP and order date; no pagination. Settlement due date remains per settlement, calculated using the agreed offer policy. `transactionId` identifies the run; each logical message gets a fresh messageId; a retransmission keeps the same identity and business content. RESPOND and FINAL reference the preceding logical message via `inReplyToMessageId`. A new proposal after a response references that response and retains the run ID. Store the full signed snapshots and ACK evidence. Reject invalid role, phase, reference, duplicate identity with changed content, or a change to already final figures. Persist result before ACK; retry lost FINAL with the same identity until authenticated receipt.

PROPOSE is PENDING, contains no accord. RESPOND contains accord for every included settlement, with true only if all commercial components, currency and obligation direction match the proposal. False requires dispute and differing `diffValue` (response minus proposal); pending codes are SETTLEMENT_WINDOW_NOT_REACHED and AWAITING_INFORMATION. Status is DISPUTED for a disputed component, otherwise PENDING, even when all accord values are true. A response answers exactly the proposed settlement identities. If mixed, the initiator resubmits the true subset as a new PROPOSE (same run, new message ID); the counterparty RESPOND confirms that subset, then initiator FINAL. Unmatched settlements may be negotiated separately in later proposals. Do not finalize a mixed batch. FINAL may contain only the exact accepted proposal set with identical agreed amounts, accord true, and AGREED status. Receivers validate reference chain, roles, identity, totals and exact agreed commercial values; no mutation of accepted records. ACK is not commercial assent; authenticated receipt of final reaffirmation closes the exchange. If lost, retransmit final, do not create another obligation.

`contracts[]` are Beckn snapshots, not order updates; include required minimal commitments and settlement IDs. Each settlement uses `IONSettlementReconciliation` in settlementAttributes (not IONPayment). Economic identity: BAP/BPP pair, Contract.id and Settlement.id. Post-agreement refund, chargeback or correction is a separate adjustment with `relatedSettlementId`, new Settlement.id and recoveryAmount where applicable. Order amount, refund, commission, withholding and netPayable are network amounts. Finder fee may be revised by bilateral agreement. BAP markup and independent subsidies are excluded. Internal BPP allocation is outside the commercial agreement; the agreed total and obligation direction cannot change unilaterally. For BAP collection, the BAP remits netPayable; for BPP collection, the BPP remits commission to BAP, subject to explicit adjustments. `settlementObligations` identifies actual debtor/creditor where different; no double counting intermediary transfers. SEAM validates and moves funds after reconciliation and is outside R2. No payout instruction or assumption of particular payment rail.

Summary totals cover only included settlements. Existing agreedCount and totalAgreed fields in RESPOND report matching figures, not final acceptance; FINAL reports final accepted figures. Sum amount components and counts; currency IDR for Trade. An asynchronous error does not constitute a business response or agreement; correlate to the failed message and retry same logical request only when outcome is uncertain, or create a new request after a definitive failure/correction.

Examples: the shared
[`reconcilliation/`](../../../../flows/core/api/v2.0.0/reconcilliation/README.md)
tree contains independently valid wire messages for both initiators and final
reaffirmation; the two original example files show a mixed response and
proposal. Do not infer sequence from filenames alone. See
[Settlement pack](../common/Settlement/v1/README.md) for fields and dispute
codes.
