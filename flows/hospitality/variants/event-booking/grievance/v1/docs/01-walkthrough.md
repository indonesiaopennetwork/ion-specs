# Hospitality Grievance Variant v1 walkthrough

Start with the [Event Booking happy path](../../../../../patterns/event-booking/v1/docs/01-happy-path.md). These examples show what changes from that baseline. The message links open the exact request or callback. The paths and values describe the current draft fixtures.

## SC43 · Order grievance and dispute escalation

A rejected admission credential becomes a common ION grievance. The seller proposes reissuance, the buyer accepts that version, and the seller reports completion and resolution.

[Full message sequence](scenarios/SC43.sequence.json) · [All wire payloads](../examples/order-grievance-and-escalation/)

| Message and direction | What changes | JSON path | Sample value |
| --- | --- | --- | --- |
| [12 `on_status`](../examples/order-grievance-and-escalation/12_on_status.json) · BPP → BAP | The Seller App reports the failed admission check on the existing ticket. | `message.contract.performance[0].performanceAttributes.admissionCheck.result` | `"INVALID"` |
| [13 `support`](../examples/order-grievance-and-escalation/13_support.json) · BAP → BPP | The Buyer App opens a grievance for the order. | `message.support.orderId` | `"966700e7-e13d-5a77-b7e9-d83d56bf4e69"` |
|  |  | `message.support.supportAttributes.grievanceId` | `"CASE1"` |
|  |  | `message.support.supportAttributes.eventType` | `"OPENED"` |
|  |  | `message.support.supportAttributes.category` | `"ADMISSION_CREDENTIAL_REJECTED"` |
| [14 `on_support`](../examples/order-grievance-and-escalation/14_on_support.json) · BPP → BAP | The seller reports that it acknowledged the case. | `message.support.supportAttributes.eventType` | `"ACKNOWLEDGED"` |
|  |  | `message.support.supportAttributes.caseStatus` | `"OPEN"` |
| [15 `on_support`](../examples/order-grievance-and-escalation/15_on_support.json) · BPP → BAP | The seller proposes a specific version of the remedy. | `message.support.supportAttributes.eventType` | `"RESOLUTION_PROPOSED"` |
|  |  | `message.support.supportAttributes.resolution.proposalId` | `"RES-CASE1"` |
|  |  | `message.support.supportAttributes.resolution.version` | `1` |
| [16 `support`](../examples/order-grievance-and-escalation/16_support.json) · BAP → BPP | The buyer accepts that version. | `message.support.supportAttributes.decision.proposalId` | `"RES-CASE1"` |
|  |  | `message.support.supportAttributes.decision.version` | `1` |
|  |  | `message.support.supportAttributes.decision.result` | `"ACCEPTED"` |
| [17 `on_support`](../examples/order-grievance-and-escalation/17_on_support.json) · BPP → BAP | The seller reports credential reissuance completed. | `message.support.supportAttributes.execution.actionExecutions[0].status` | `"COMPLETED"` |
|  |  | `message.support.supportAttributes.execution.actionExecutions[0].executionReference` | `"CREDENTIAL-REISSUE-CASE1"` |
| [18 `on_support`](../examples/order-grievance-and-escalation/18_on_support.json) · BPP → BAP | The seller reports the case resolved. | `message.support.supportAttributes.eventType` | `"RESOLVED"` |
|  |  | `message.support.supportAttributes.caseStatus` | `"RESOLVED"` |

**Review note.** The packet exchange uses the existing support API. The scenario does not demonstrate SATU escalation.
