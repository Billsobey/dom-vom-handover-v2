# Immediate Next Technical Spike

Title: Hosting + Salesforce governance validation for DOM/VOM write path

## Goal

Prove the minimum production-safe integration path for 2026 implementation start.

## Scope

1. Validate target hosting/deployment path for implementation code.
2. Confirm Salesforce write-back contract (required fields, status model, dedupe rules, audit metadata).
3. Confirm failure-mode behavior (retry, manual fallback, operator visibility).

## Inputs

- `docs/integration-options.md`
- `docs/decision-log.md`
- `prototype/ruby/`
- `prototype/typescript/`

## Deliverables

1. One-page integration contract v1 (field list + source of truth + owner).
2. One sequence diagram for read/write lifecycle.
3. Go/no-go recommendation for Option B baseline.

## Exit criteria

1. Tom can begin implementation with agreed contract assumptions.
2. Governance blockers are explicitly tracked with owners and dates.
3. Fallback trigger is documented and approved.
