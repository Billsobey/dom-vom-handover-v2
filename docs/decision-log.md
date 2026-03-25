# Decision Log (Handover v2)

Date: 2026-03-25  
Owner: Bill Sobey  
Audience: DOM/VOM engineering, admissions stakeholders, integration owners

## Decision 1: Rails baseline source for handover package

- Decision: Use latest `uop-dom-2026` as the code baseline for `prototype/ruby`.
- Why: Existing handover snapshot had diverged from current implementation behavior and tests.
- Status: Applied.

## Decision 2: Requirements ID continuity policy

- Decision: Preserve existing requirement IDs (`CH-UT-*`, `CH-OUT-*`, `CH-REQ-*`, `CH-REV-*`) and extend numbering for new coverage.
- Why: Keeps historical mapping/reporting stable while enabling substantial new requirement coverage.
- Status: Applied.

## Decision 3: Handover packaging model

- Decision: Ship a reproducible zip artefact from this project hub using a script, not a manual ad-hoc export.
- Why: Ensures consistent intake for external dev teams and repeatability across updates.
- Status: Applied.

## Decision 4: Coverage visibility model

- Decision: Keep explicit covered/partial/missing mapping for `CH-UT` and `CH-OUT`, and maintain expanded `CH-REQ`/`CH-REV` requirements in the suite doc.
- Why: Separates implementation-state reporting from broader acceptance and governance requirements.
- Status: Applied.

## Open blockers

1. Dedicated accommodation callback persistence flow remains unresolved (`CH-UT-12`, `CH-OUT-19`).
2. `academic_call_required` flag not yet represented as explicit user-flow branch (`CH-OUT-18`).
3. Operational Salesforce write-path semantics still partial (`CH-OUT-20`).

## Assumptions

1. Consuming teams will transplant code selectively into their own repo and CI standards.
2. This hub is a handover and acceptance baseline, not a production deployment repository.
3. ID continuity is required for stakeholder sign-off and historical traceability.
