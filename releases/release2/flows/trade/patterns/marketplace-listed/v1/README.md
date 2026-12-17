# Trade Marketplace Listed Pattern v1

This flow specializes Storefront for a third-party marketplace BAP routing an
order to an independent seller BPP. Seller-imposed platform charges may use `PLATFORM_FEE`, and `collectedBy=BAP` represents marketplace
payment collection. No additional schema pack was required.

The common reconciliation lifecycle applies; see the R2 lifecycle rules. The common role-bound reconciliation contract applies.

See [`pattern.yaml`](pattern.yaml) and
[`docs/01-happy-path.md`](docs/01-happy-path.md).

Complete action payloads are maintained in the mutable companion
[`marketplace-listed/v1/`](../../../../../../../examples/release2/flows/trade/patterns/marketplace-listed/v1/)
directory.



R2 commercial rule: one provider per network contract; a unified cart may fan out to separate orders. Buyer finder fee is the inter-participant commission in ALL_INCLUSIVE. COST_PLUS markup is excluded from the network order and seller invoice. Internal marketplace allocations remain outside network reconciliation.

See [common lifecycle rules](../../../R2-lifecycle-rules.md) and [common branches](../../../R2-branch-rules.yaml) for optional post-confirmation workflows.
