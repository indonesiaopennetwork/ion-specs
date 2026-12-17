# Release 2 companion examples

These mutable, non-normative examples target the frozen contracts under
[`releases/release2/`](../../releases/release2/README.md). They may evolve after
Release 2 is published, but every payload must remain compatible with Release 2.

## Contents

- [`flows/trade/patterns/storefront/v1/`](flows/trade/patterns/storefront/v1/) —
  complete Storefront action payloads, including return and substitution
  sequences.
- [`flows/trade/patterns/marketplace-inhouse/v1/`](flows/trade/patterns/marketplace-inhouse/v1/) —
  first-party and consignment marketplace payloads.
- [`flows/trade/patterns/marketplace-listed/v1/`](flows/trade/patterns/marketplace-listed/v1/) —
  independent-seller marketplace payloads.
- [`flows/trade/patterns/online-food-delivery/v1/`](flows/trade/patterns/online-food-delivery/v1/) —
  prepared-food ordering, cancellation, and handover payloads.
- [`flows/trade/variants/cancellation/v1/`](flows/trade/variants/cancellation/v1/) —
  preview, buyer, rejected, and seller-initiated cancellation payloads.
- [`core/api/v2.0.0/reconcilliation/`](core/api/v2.0.0/reconcilliation/) —
  `/reconcile` and `/on_reconcile` action payloads, including the BAP-initiated
  and BPP-initiated sequences.

Normative pattern and variant requirements remain under the Release 2
[`flows/`](../../releases/release2/flows/) tree. The reconciliation endpoints
remain defined by the Release 2 core API.
