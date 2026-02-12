# Clearing 2026: 11 Steps to victory (Short Version)

> **Purpose:** Meeting prep for DDE catch-up (Tue 2026-02-10) and Course Sailor + DOM demo (Wed 2026-02-11).  
> **Use:** Walk through the 11 items quickly; each has a status plus a couple of high-level observations and “what we need next”.

---

## Tue (DDE catch-up) focus

- Align on what’s “done” vs what’s “in-flight” (steps 1-2 done; most others are integration/productionisation).
- Surface the biggest dependencies: Salesforce object design, course feed/source-of-truth, and reporting semantics.
- Agree the next 1-2 weeks of engineering priorities (tests + data ingestion + Salesforce integration path).

---

## Wed (Course Sailor + DOM demo) focus

- Demonstrate the DOM/VOM user journey end-to-end (prototype baseline vs Rails build).
- Show how course-page CTAs and phase-based messaging will hand off into the DOM journey.
- Capture stakeholder decisions needed on Salesforce fields, reporting outputs, and operational workflow assumptions.

---

## The 11 Steps (short)

1. **Documentation consolidation and remastering** (Complete). We have a searchable, versioned set of artefacts for scripts, tariffs, reporting guidance, and risk context. This is now our baseline for implementation, testing, and stakeholder alignment.

2. **Stakeholder sessions processed** (Complete). Key stakeholder sessions have been captured and synthesised into requirements and decisions. The remaining work is less “discovery” and more “delivery and integration”.

3. **Requirements and test suite development** (In progress). Requirements exist and are being used as test cases, but coverage gaps remain (user types/outcomes). Next focus is closing the missing/partial scenarios and making automated coverage the default gate for changes.

4. **Working prototype development** (Prototype complete; Rails implementation in progress). Prototype validated the end-to-end journey; Rails build has the wizard and core services in place but needs automation around data ingestion, Salesforce integration, and test parity with the prototype.

5. **Salesforce course object development** (In progress). Direction is to derive course truth from UNIT-e/SITS, with CMS as the “status conditioning” layer (published/in-clearing/vacancies). Next focus is locking the required fields and agreeing the sync strategy so DOM/VOM can reliably read course state.

6. **API endpoints for SITS course feed** (In progress). We can receive course instance data, but the transition off UNIT-e (especially tariff data) is not complete. Next focus is clarifying what SITS will provide in the new model and how we will keep tariffs and “in clearing” status current (batch vs near real-time).

7. **Salesforce object design iteration** (In progress). The object model is being refined around what DOM/VOM needs to write (enquiries/decisions) and read (course status). Next focus is agreeing key field semantics (e.g., digital offer vs verbal offer), permissions, and dedupe/handoff workflows.

8. **Operational change minimisation** (In progress). The intent is additive change with parallel running: preserve existing workflows while providing a better tool. Next focus is clarifying training/support expectations and ensuring the “escape hatches” are explicit (manual override, legacy fallback).

9. **Reporting and analytics strategy** (In progress). We need a coherent story from DOM/VOM events through Salesforce dashboards and GA4. Next focus is finalising the event schema, agreeing dashboard outputs, and ensuring attribution (including UTMs) is consistent across systems.

10. **Enquiry form evolution** (In progress). The form is an on-ramp that evolves from now through July into full DOM on results day. Next focus is locking the phased scope (what changes when), ensuring data persistence across phases, and validating Salesforce field mapping early to avoid rework in July/August.

11. **Course page design iterations** (In progress). CTAs and messaging must change by phase (pre-clearing, clearing opens, results day, post-results). Includes design iterations to **course search results and clearing vacancies search**. Next focus is producing the milestone designs, implementing phase detection, and validating that the DOM handoff preserves context (course, UTMs) without adding friction.

---

## Suggested “ask” list to close the meeting

- Confirm Salesforce field semantics needed for DOM/VOM reporting and operations (including offer outcomes and status tracking).
- Confirm course source-of-truth approach and update cadence (what comes from SITS vs CMS vs Salesforce, and when).
- Confirm what “done” means for July readiness (enquiry form phase + reporting + course feed + minimum viable Salesforce integration).

