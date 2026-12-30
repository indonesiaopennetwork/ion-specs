# Hospitality Admission Controls Variant v1 walkthrough

Start with the [Event Booking happy path](../../../../../patterns/event-booking/v1/docs/01-happy-path.md). These examples show what changes from that baseline. The message links open the exact request or callback. The paths and values describe the current draft fixtures.

## SC17 · Named versus bearer and duplicate scan

The scenario is named Named versus bearer. Its issued-ticket fixture marks both displayed tickets as named. The later messages demonstrate single-use redemption and duplicate-scan reporting.

[Full message sequence](scenarios/SC17.sequence.json) · [All wire payloads](../examples/named-and-bearer-admission/)

| Message and direction | What changes | JSON path | Sample value |
| --- | --- | --- | --- |
| [08 `on_confirm`](../examples/named-and-bearer-admission/08_on_confirm.json) · BPP → BAP | The issued ticket links an attendee and declares named admission. | `message.contract.performance[0].performanceAttributes.rights.named` | `true` |
|  |  | `message.contract.performance[0].performanceAttributes.attendeeRef` | `"ATT-1"` |
|  |  | `message.contract.performance[1].performanceAttributes.rights.named` | `true` |
| [12 `on_status`](../examples/named-and-bearer-admission/12_on_status.json) · BPP → BAP | The Seller App reports the first successful admission and its count. | `message.contract.performance[0].performanceAttributes.admissionCheck.result` | `"ACCEPTED"` |
|  |  | `message.contract.performance[0].performanceAttributes.admissionState` | `"REDEEMED"` |
|  |  | `message.contract.performance[0].performanceAttributes.usage[0].entries` | `1` |
| [14 `on_status`](../examples/named-and-bearer-admission/14_on_status.json) · BPP → BAP | A repeat scan is reported with the entry count still unchanged. | `message.contract.performance[0].performanceAttributes.admissionCheck.result` | `"DUPLICATE"` |
|  |  | `message.contract.performance[0].performanceAttributes.usage[0].entries` | `1` |

**Review note.** The bearer alternative needs its own example if we want the walkthrough to demonstrate that distinction. Status reports an admission outcome. It does not itself scan a ticket.

## SC18 · Re-entry, restricted zones and entry windows

The ticket permits two entries to the MAIN zone. Later status messages show the count progressing and the ticket reaching its terminal admission state.

[Full message sequence](scenarios/SC18.sequence.json) · [All wire payloads](../examples/reentry-and-zone-restrictions/)

| Message and direction | What changes | JSON path | Sample value |
| --- | --- | --- | --- |
| [08 `on_confirm`](../examples/reentry-and-zone-restrictions/08_on_confirm.json) · BPP → BAP | The ticket carries the re-entry limit and zone scope. | `message.contract.performance[0].performanceAttributes.rights.maxEntriesPerSession` | `2` |
|  |  | `message.contract.performance[0].performanceAttributes.rights.reentryAllowed` | `true` |
|  |  | `message.contract.performance[0].performanceAttributes.rights.zoneIds` | `["MAIN"]` |
| [12 `on_status`](../examples/reentry-and-zone-restrictions/12_on_status.json) · BPP → BAP | The first reported entry leaves the ticket active. | `message.contract.performance[0].performanceAttributes.usage[0].entries` | `1` |
|  |  | `message.contract.performance[0].performanceAttributes.admissionState` | `"ACTIVE"` |
| [14 `on_status`](../examples/reentry-and-zone-restrictions/14_on_status.json) · BPP → BAP | The second entry exhausts the example's rights. | `message.contract.performance[0].performanceAttributes.usage[0].entries` | `2` |
|  |  | `message.contract.performance[0].performanceAttributes.admissionState` | `"REDEEMED"` |

## SC38 · Invalid credential at gate

The venue rejects a credential. The Seller App reports the outcome while the existing booking and ticket remain active.

[Full message sequence](scenarios/SC38.sequence.json) · [All wire payloads](../examples/invalid-credential/)

| Message and direction | What changes | JSON path | Sample value |
| --- | --- | --- | --- |
| [12 `on_status`](../examples/invalid-credential/12_on_status.json) · BPP → BAP | Performance carries the failed admission check and unaffected ticket state. | `message.contract.performance[0].performanceAttributes.admissionCheck.checkRef` | `"SCAN-INVALID"` |
|  |  | `message.contract.performance[0].performanceAttributes.admissionCheck.result` | `"INVALID"` |
|  |  | `message.contract.performance[0].performanceAttributes.admissionState` | `"ACTIVE"` |
