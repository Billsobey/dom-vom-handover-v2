# Decision Log (Handover v1)

Date: 2026-02-12  
Owner: Bill Sobey  
Audience: Tom, Rupert, Jason, Clare, TIS stakeholders

## Decision 1: 2026 implementation path

- Decision: Use Hybrid model (Option B) as primary path.
- Why: Balances delivery speed, governance, and operational reliability.
- Status: Proposed for immediate implementation planning.

## Decision 2: Runtime authority for eligibility logic

- Decision: Keep eligibility and tariff logic data-driven and externally governed, then project required outputs into CRM.
- Why: Avoids duplicating rule logic in multiple systems during time-constrained Clearing delivery.
- Status: Proposed.

## Decision 3: Fallback posture for Clearing week

- Decision: Keep an explicit fallback mode that can run with controlled dataset input if upstream integration is delayed.
- Why: Integration timing risk remains material for 2026.
- Status: Required guardrail.

## Known blockers

1. Final system-of-record confirmation for tariff/eligibility fields.
2. Salesforce governance boundaries for write-back and reporting fields.
3. Hosting and integration ownership across TIS/SRS/Web/CRM.
4. Deployment and rollback approvals for peak period.

## Assumptions

1. "Do nothing" is not acceptable for 2026 operational readiness.
2. Tom needs implementation-ready assets now, not further prototype refinement.
3. Both Ruby and TypeScript prototypes are reference implementations, not production code.

## Review checkpoint

- Target: Confirm owner and timeline with Rupert/Jason/Clare channel by Friday.
- Output required: Named next spike owner and date for technical review.
