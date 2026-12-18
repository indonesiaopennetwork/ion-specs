# Breaking changes and migration

| Change | Classification | Reviewer action |
|---|---|---|
| Shared reconcile/on_reconcile action ownership, required phase/orderDate/status, final reaffirmation | Wire and behaviour breaking for old R2 consumers | Update both roles and Logistics; validate signatures, phase chains, mixed accord and retry. |
| OFD CRC moves from Hospitality to Trade | Semantic/routing migration | Add Trade CRC routing and update catalogues; leave R1 and dine-in classification intact. |
| ACK of accepted on_confirm required for completed exchange | Behavioural | Persist acceptance, recover lost ACK/callback, prevent duplicate payment/order. |
| Commercial model and promotion allocation | Financial semantics | Exclude BAP-only markup/subsidy; mutually agree finder fee at reconciliation; test rounding and refunds. |
| New optional properties, enum values and lifecycle states | Additive, may break closed generated clients | Regenerate models and handle unknown/unsupported optional features explicitly. |
| Multiple performances and reverse lifecycle | Behavioural | Track per-object state and quantities; do not close order on first delivery. |
| Payment authorisation, refund events | Additive/conditional | Distinguish capture, reversal and refund completion; verify original collector responsibility. |

No Release 1 or vendored schema modifications intended. See exact object diff for required-field and enum changes. No runtime compatibility certification.
