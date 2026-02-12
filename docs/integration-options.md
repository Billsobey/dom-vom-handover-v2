# Integration Options (A/B/Fallback)

Date: 2026-02-12

## Option A: End-to-end platform-first integration

Summary:
- Full integration route through institutional stack before broad rollout.

Pros:
- Cleaner long-term architecture ownership.

Cons:
- Highest schedule risk for 2026 if dependencies slip.

When to choose:
- Only with confirmed capacity, scope lock, and delivery dates.

## Option B: Hybrid controlled rollout (Recommended)

Summary:
- Use governed eligibility/tariff data source for DOM/VOM decisioning.
- Sync minimal required fields to Salesforce.
- Implement constrained write-back for outcomes/reporting.

Pros:
- Best speed/risk balance for 2026.
- Limits duplicate rule engines.

Cons:
- Requires clear ownership and field-level contract.

When to choose:
- Default path for credible 2026 delivery.

## Fallback: Constrained operational mode for Clearing week

Summary:
- Run with a controlled dataset and strict manual governance if upstream integration fails or is partially unavailable.

Pros:
- Preserves service continuity under dependency uncertainty.

Cons:
- More operational overhead and reconciliation checks.

Trigger conditions:
1. Critical integration dependency not available by agreed go/no-go date.
2. Inability to validate production-safe write-back and audit paths.
3. Unresolved field ownership conflicts.

## Dependency owners (initial draft)

1. DOM/VOM implementation owner: Tom
2. Prototype-to-implementation handover owner: Bill
3. Salesforce governance and schema owner: Salesforce/TIS owner (confirm named individual)
4. Hosting and deployment owner: Web/TIS platform owner (confirm named individual)
5. Course/tariff data stewardship owner: SRS/Admissions data owner (confirm named individual)
6. Reporting definition owner: CRM reporting owner (confirm named individual)

## Immediate decision request

Confirm within this week:
1. Primary option (A vs B)
2. Fallback trigger date and approver
3. Named owners for unresolved dependency roles
