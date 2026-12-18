# Release 2 Rego work records

**Status:** Active implementation record

**Decision date:** 2026-11-25

**Target:** `releases/release2/`

This directory records the delivery design, tooling design, and candidate-rule
inventory for
adding ION-authored Rego business rules to Release 2 and distributing them for
enforcement by the ONIX OPA Policy Checker plugin.

These documents are internal work records. The durable architecture, authoring,
and operator guidance has moved to [`../../OPA/`](../../OPA/). These records
do not by themselves make a rule normative or publish Release 2.

## Documents

- [`ION_Rego_Tooling_Design.md`](ION_Rego_Tooling_Design.md) — build inputs and
  outputs, deterministic checks, release-gate integration, direct-bundle
  configuration, and ONIX end-to-end testing.
- [`ION_Rego_Implementation_Plan.md`](ION_Rego_Implementation_Plan.md) —
  delivery design, implemented foundation, numbered remaining roadmap,
  validation contract, and publication acceptance criteria.
- [`ION_Rego_Trade_Rule_Candidates.md`](ION_Rego_Trade_Rule_Candidates.md) —
  English-language candidate ledger for the Storefront flow and the
  current Common and Trade extension packs.

Public documents:

- [`../../OPA/ION_Rego_Architecture.md`](../../OPA/ION_Rego_Architecture.md)
- [`../../OPA/ION_Rego_Authoring_Guide.md`](../../OPA/ION_Rego_Authoring_Guide.md)
- [`../../OPA/ION_Rego_Rule_Creation_Workflow.md`](../../OPA/ION_Rego_Rule_Creation_Workflow.md)
- [`../../OPA/ONIX_Rego_Integration.md`](../../OPA/ONIX_Rego_Integration.md)

## Governing inputs

The work is governed by:

- `docs/spec-governance/ION_Release_Architecture.md`;
- `docs/spec-governance/ION_Release_Channel_Policy.md`;
- `docs/spec-governance/ION_Schema_Style_Guide.md`;
- `docs/spec-governance/ION_Schema_Design_Guide.md`;
- `releases/release2/release.yaml`;
- `releases/release2/README.md`; and
- the ONIX OPA Policy Checker documentation at
  `/Volumes/work/work/beckn/repos/beckn-onix/pkg/plugin/implementation/opapolicychecker/README.md`.

## Relationship to the older conditional-policy proposal

`docs/temp/ION_ONIX_Conditional_Policy.md` predates the current ONIX OPA Policy
Checker contract. Its rule examples and three-case testing principle remain
useful review inputs, but its proposed root `policies/onix-conditional/` layout,
pack-fragment input model, `deny` query shape, loading behavior, and error format
are superseded for Release 2 by these records.

The older document must not be used as the implementation contract without a
rule-by-rule review against current Release 2 schemas and complete Beckn message
envelopes.
