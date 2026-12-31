# Admission Controls scenarios

[Review walkthrough](01-walkthrough.md) with action changes and exact payload paths.

| Scenario | Case | Focus | Payloads |
| --- | --- | --- | --- |
| [SC17](scenarios/SC17.sequence.json) | Named versus bearer and duplicate scan | Named/bearer; replay prevention | [Wire examples](../examples/named-and-bearer-admission/) |
| [SC18](scenarios/SC18.sequence.json) | Re-entry, restricted zones and entry windows | Zone and re-entry usage ledger | [Wire examples](../examples/reentry-and-zone-restrictions/) |
| [SC38](scenarios/SC38.sequence.json) | Invalid credential at gate | Gate verification/reissue | [Wire examples](../examples/invalid-credential/) |
