# DOM/VOM data model options for TIS (Jane, Clare, Becky, Tom)

**Date:** 2026-02-12  
**Prepared by:** Bill Sobey (updated with WT-600 Jira context via Atlassian MCP)

## Purpose

Provide a single recommendations note for upcoming TIS conversations that:
- presents three implementation options (as requested by Jane, Clare, and Becky),
- explains the mental model for how the Salesforce Courses Object, CMS eligibility checker, and SITS integration fit together (as requested by Tom).

## What we heard on 11 Feb

- The DOM/VOM prototype is strongly supported and seen as operationally transformational.
- "Do nothing" is not considered viable.
- The major risk is integration/governance rather than front-end prototype quality.
- Current call-handler operations are fragile: script document + tariff spreadsheet + direct Salesforce editing.
- Team intent is minimal Salesforce touchpoints and minimal operational disruption.
- Timing pressure is significant: confidence and training needed before Easter and July/August peak.

## What the prototypes already prove (code-verified)

- Both in-repo prototypes (React and Rails) implement the same core journey: triage, routing, exclusions, eligibility input, outcomes, and handoff.
- Decisioning is data-driven from the lowest-tariff dataset (`189` rows) with route types (`GREEN/RED/BLUE`) mapped to operational outcomes.
- Cross-sell and foundation up-sell logic exist in both prototypes.
- VOM scripting is wired to route/status/outcome states, including compliance wording.
- Current code constraints: simulated CRM service layer and curated course dropdown in React UI.

## Mental model: how the three data domains fit together

1. **SITS/UNIT-e remains the upstream institutional source for core course facts.**  
SITS provides canonical course identity/structure. SITS API progress is positive but delivery certainty for all needed 2026 fields is still mixed.

2. **CMS eligibility checker means WT-600 (completed), not just prototype logic.**  
`WT-600` ("Course eligibility checker database") is **Deployed** (resolved **2026-01-29**) and is the intended CMS capability for this space. It already defines and governs:
- course-level eligibility records under CMS Courses,
- thresholds `P >= S >= Co >= Ct >= CF >= F` with save-time validation,
- six tariff-band message scenarios (`t` comparisons),
- cross-sells (alternative courses + associated foundation route),
- operational controls (draft/active/retired, versioning, audit trail, super-user-only edits),
- rule that eligibility is served only when `In-Clearing = true`,
- safe handling of legitimately missing thresholds (for example, no `CF`).

3. **Salesforce is the system of record for CRM workflow and reporting outcomes.**  
Salesforce should hold enquiry/application workflow state and reporting-critical outputs. It does not need to be the primary rule engine for eligibility thresholds/messages.

4. **DOM/VOM runtime should read CMS eligibility and write CRM outcomes.**  
For 2026, DOM/VOM should consume CMS eligibility decision data (WT-600 model), then write outcomes/events to Salesforce with dedupe and audit guardrails.

5. **Integration principle: projection over duplication.**  
Sync only required fields from CMS into Salesforce Courses Object for lookup/reporting. Avoid re-implementing full eligibility rule logic in Salesforce unless explicitly chosen.

## Three options to present to TIS

## Option 1: Full SRS/TIS-led end-to-end integration (target-state first)

**Summary:** Route delivery through the full programme path (SITS -> integration stack -> Salesforce-first runtime logic).  
**Pros:** Strong long-term architecture consistency and platform ownership.  
**Cons:** Highest schedule risk for 2026; dependency-heavy; likely recreates WT-600 rule capability in Salesforce with parity risk.  
**When to pick:** Only if TIS can commit quickly to scope, dates, and dedicated capacity with no ambiguity.

## Option 2: Hybrid controlled rollout (recommended)

**Summary:** Use CMS WT-600 capability as operational decision engine, sync a controlled subset to Salesforce Courses Object, and implement minimal DOM/VOM -> Salesforce write-back.  
**Pros:** Best balance of speed, reliability, and governance; uses already-deployed CMS capability that exceeds prototype-only logic; protects 2026 delivery while moving toward target state.  
**Cons:** Needs strict boundary ownership and a clear data contract.  
**When to pick:** If the goal is credible 2026 launch with manageable TIS effort and controlled risk.

## Option 3: CMS-led interim with constrained Salesforce dependency (contingency-first)

**Summary:** Run DOM/VOM directly from CMS eligibility and controlled imports, keep Salesforce integration to minimum required outputs, retain defined fallback paths.  
**Pros:** Fastest resilience path if upstream integration slips.  
**Cons:** More temporary governance controls and reconciliation checks.  
**When to pick:** If TIS cannot commit sufficient capacity/timeline for Option 2 soon.

## Recommendation

Adopt **Option 2** as primary plan, with **Option 3** as explicit fallback.

Why:
- It matches transcript reality: front-end/product logic is mature; integration is the bottleneck.
- It directly uses completed WT-600 capability rather than rebuilding equivalent logic in Salesforce.
- It respects Tom’s concern about overreliance on Salesforce delivery throughput.
- It preserves Salesforce workflow/reporting needs while reducing delivery blast radius.

## Decision points for the TIS session

Ask for explicit decisions on:

1. **Boundary ownership:** Which fields are mastered in SITS, CMS (including WT-600 fields), and Salesforce for 2026.
2. **Interface contract:** Minimum payloads for CMS -> Salesforce projection, DOM/VOM -> Salesforce outcome write-back, and required lookup/read operations.
3. **Runtime authority:** Confirm whether eligibility rule execution remains CMS-led (recommended) or is duplicated in Salesforce (by exception only).
4. **Release accountability and fallback:** Promotion/testing/sign-off owners plus pre-agreed degraded modes if dependencies fail in peak.

## Non-negotiable guardrails for 2026

- No "do nothing" option in decision framing.
- Keep tariff/eligibility decision basis auditable at point of decision.
- Avoid late-cycle workflow disruption for call handlers.
- Keep duplicate/conflict controls explicit (DOM + VOM concurrency, duplicate submissions, status conflicts).
- Use sandbox/progressive rollout with clear rollback criteria.

## Immediate next actions (this week)

1. Convert these options into a one-slide decision frame for Jane/Clare/Becky.
2. Produce a one-page data contract draft (`v1`) with field-level source of truth and owners.
3. Confirm API/endpoint readiness for front-end consumption of WT-600-backed data.
4. Schedule a TIS decision session with named decision owner and fallback sign-off.

## Context used

11 Feb meeting notes/briefing, both DOM/VOM codebases, and WT-600:
- React prototype: `Projects/Digital Offer Making/prototypes/app`
- Rails prototype: `uop-dom-2026`
- Jira story: `https://uop-tis.atlassian.net/browse/WT-600`
