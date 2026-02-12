# Meeting Context: DOM/VOM extract from demos (for Tom)

## Metadata
- Date: 2026-02-11
- Time: 13:00 - 14:00
- Organiser: Bill Sobey
- Source meeting: Demos: Course Sailor and Digital Offer Making
- Focus of this note: DOM/VOM-only situation awareness for Tom (non-DOM/VOM discussion omitted)

## Context
This extract isolates the DOM/VOM-relevant parts of the wider demo meeting. Informal conversation and most Course Sailor detail are intentionally excluded.

## DOM/VOM Summary
The team demonstrated a working Ruby prototype covering both:
- DOM flow: applicant self-service eligibility and offer pathway using tariff/course-rule logic.
- VOM flow: call-handler mode that dynamically presents the right script lines based on the same underlying decision engine.

The core point was that DOM and VOM are being designed as two interfaces over one rules engine, so both channels stay aligned on outcomes and policy logic.

## Current State Presented
- Existing clearing operations are highly manual:
  - A long call script (tens of pages).
  - A multi-tab "lowest tariff" spreadsheet with inconsistent structure.
  - Manual lookups, manual notes, and repeated entry into Salesforce.
- Team progress to date:
  - Legacy script/material remastered into structured markdown.
  - Requirements and acceptance criteria consolidated (multiple caller types, outcomes, and edge cases).
  - Simplified service flow modelled (triage -> confirmation/clearing routes + warm transfers).
  - Prototype run against a large test set, with substantial pass coverage and known remaining gaps.

## Technical and Delivery Position
- Prototype logic already supports:
  - Tariff-based eligibility decisions.
  - Near-miss handling (e.g., foundation cross-sell/upsell paths).
  - Special-route handling (e.g., interview-required courses).
  - A path for audit/analytics via step-level journey tracking.
- Data dependency remains central:
  - Tariff and course availability must be operationally reliable for 2026.
  - Team expectation remains a "must ship" contingency if full upstream automation is delayed.

## Integration Constraint Raised in Meeting
- Salesforce integration is the critical dependency to move from prototype to operational use.
- A proposed Salesforce course object/spec has been produced and iterated.
- Cross-team friction is currently slowing progress:
  - Responsibility is being passed between teams (project, BAU, integration stakeholders).
  - Scope sensitivity around SRS integration changes is constraining commitments.
  - Concern raised that additional integration change could impact wider SRS project timelines.

## Options Discussed (DOM/VOM Deployment)
- Option 1: Full integration path (preferred end state, highest dependency).
- Option 2: Sandbox-led/light-touch route with most build work already prepared by DOM/VOM team, then promote once accepted.

No viable "do nothing" path was accepted in discussion, given clearing business impact and timeline pressure.

## Risks Highlighted for Tom
- Timeline risk: delays in integration decisions reduce runway for training and operational readiness before clearing.
- Governance risk: additional stakeholders becoming active decision gates may slow decisions and dilute delivery autonomy.
- Dependency risk: if ownership is fragmented across teams, critical DOM/VOM decisions may stall despite technical readiness.

## Immediate Next Steps Raised
- Secure an early decision meeting with Rupert focused on concrete deployment options.
- Continue hardening remaining prototype edge cases while integration path is decided.
- Prepare an escalation-ready options narrative if decision latency continues.
- Keep DOM+VOM parallel for 2026 and avoid waiting for a perfect end-state integration before operational planning.
