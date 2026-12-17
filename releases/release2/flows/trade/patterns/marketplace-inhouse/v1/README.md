# Trade Marketplace In-house Pattern v1

This flow specializes Storefront for a first-party or consignment marketplace
that holds stock, invoices centrally, and fulfils from its own centres. All wire
fields use existing Release 2 packs; no root schema migration was required.

Brand consignment and payout are internal marketplace relationships and are not
represented. The common reconciliation lifecycle applies; see the R2 lifecycle rules.

See [`pattern.yaml`](pattern.yaml) and
[`docs/01-happy-path.md`](docs/01-happy-path.md).

Complete action payloads are maintained in the mutable companion
[`marketplace-inhouse/v1/`](../../../../../../../examples/release2/flows/trade/patterns/marketplace-inhouse/v1/)
directory.



R2 commercial rule: one provider per network contract; a unified cart may fan out to separate orders. Buyer finder fee is the inter-participant commission in ALL_INCLUSIVE. COST_PLUS markup is excluded from the network order and seller invoice. Internal marketplace allocations remain outside network reconciliation.

See [common lifecycle rules](../../../R2-lifecycle-rules.md) and [common branches](../../../R2-branch-rules.yaml) for optional post-confirmation workflows.
