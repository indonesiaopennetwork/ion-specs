# online-food-delivery

Prepared food ordering, including restaurant and cloud kitchen providers; delivery and self pickup.

Reference profile. Reuse Storefront shared actions and applicable policies. See [R2 lifecycle rules](../../../R2-lifecycle-rules.md). No independent multi-provider contract.

See [common lifecycle rules](../../../R2-lifecycle-rules.md) and [common branches](../../../R2-branch-rules.yaml) for optional post-confirmation workflows.

Material preparation or delivery delays are appended to
`performanceAttributes.delayEvents[]` in the full `/on_status` snapshot without
changing the current Performance state. The event itself does not change payment
state or record consent. If `buyerActionRequired` is true, the buyer responds
separately through `/update` or `/cancel`.
