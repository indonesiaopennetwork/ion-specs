# Event Booking documentation

- [Happy path](01-happy-path.md) walks through each request and callback with exact paths and values.
- [Booking scenarios](02-booking-scenarios.md) shows the differences for recovery and catalogue cases.
- [SC01 business fixture](SC01.fixture.json) describes the baseline case.
- [Runtime rules](runtime-rules.md) describe proposed outcomes and failures.
- [Scenario trace](scenario-trace.json) identifies the owning flow and packet paths for all 44 cases. SC24 is deferred.
- [Variant index](../../../../variants/event-booking/README.md) links the additional capabilities.
- [Runtime branch test plan](../../../../docs/event-booking/BRANCH_TEST_PLAN.md) covers participant integration.

## Cases owned by the pattern

These cover the default journey, checkout and payment recovery, seller models, and baseline policy checks. Some recovery fixtures use numbered seats to illustrate the failure; the recovery rule also applies to general admission.

| Scenario | Case | Focus | Payloads |
| --- | --- | --- | --- |
| [SC01](SC01.sequence.json) | Unreserved festival admission | Capacity count; issue 3 distinct tickets | [Wire examples](../examples/) |
| [SC21](scenarios/SC21.sequence.json) | Expired or abandoned hold | Release; no confirmed contract | [Wire examples](../examples/expired-or-abandoned-hold/) |
| [SC23](scenarios/SC23.sequence.json) | Sold out, limits and closed sales | Sales window, limit, capacity errors | [Wire examples](../examples/sold-out-limits-and-sales-window/) |
| [SC33](scenarios/SC33.sequence.json) | Payment failure before confirmation | Release after definitive failure | [Wire examples](../examples/payment-failed-before-confirmation/) |
| [SC34](scenarios/SC34.sequence.json) | Payment succeeds but confirmation uncertain | Verify before retry/refund | [Wire examples](../examples/payment-succeeded-confirmation-uncertain/) |
| [SC35](scenarios/SC35.sequence.json) | Payment arrives after hold expiry | Reacquire or reverse late payment | [Wire examples](../examples/payment-after-hold-expiry/) |
| [SC36](scenarios/SC36.sequence.json) | Duplicate booking versus legitimate repeat | Intent proof; linked reversal | [Wire examples](../examples/duplicate-booking-recovery/) |
| [SC41](scenarios/SC41.sequence.json) | Direct seller versus marketplace BPP | Provider identity and partitioned stock | [Wire examples](../examples/direct-seller-and-marketplace/) |
| [SC42](scenarios/SC42.sequence.json) | Policy and category interpretation | CRC/terms validation and snapshot | [Wire examples](../examples/policy-and-category-checks/) |
