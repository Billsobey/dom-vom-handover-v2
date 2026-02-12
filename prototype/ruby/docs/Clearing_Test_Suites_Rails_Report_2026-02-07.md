# Clearing Test Suites – Rails Coverage Report (Draft)

Date: 2026-02-07

Single source of truth for requirements:
- `Projects/Digital Offer Making/docs/Clearing_Test_Suites.md`

Prototype baseline report (latest run referenced by this comparison):
- `Projects/Digital Offer Making/docs/Clearing_Test_Suites_Report_2026-02-06.md`

Rails app under review:
- `uop-dom-2026`

## Summary (Rails vs Prototype Feb 6 Report)

Where Rails matches the Feb 6 prototype report well:
- Suite 1 routing screens exist for the main triage paths (DOM + VOM script parity for most pages).
- Suite 2 outcomes for Clearing eligibility (verbal offer, interview, portfolio, refer admissions, course closed, cross-sell, up-sell) are implemented in the Rails decision/service + OfferCard UI.
- Compliance disclaimer language exists on the verbal offer UI (CH-OUT-28 intent).
- Status-check flow covers the core UCAS status combinations in the UI.

Where Rails is behind the Feb 6 prototype report:
- Data ingestion: prototype decisioning is driven from `Lowest_Tariff_Link.json` (189 rows). Rails currently relies on a small seeded `Course` set unless you run the importer task.
- Test automation: prototype has 51 passing tests (Vitest). Rails has no equivalent automated suite wired to the same requirements doc yet.
- Some outcomes/operational items remain partial or missing (same general category as the prototype report calls out: accommodation callback capture and Salesforce write-path operationalisation).

## Coverage Matrix (Key CH-* IDs)

Rails tracking file:
- `uop-dom-2026/docs/clearing_test_suites_mapping.yml`

Automation support (does not copy requirements):
- `uop-dom-2026/lib/tasks/clearing_test_suites.rake` reads `../Projects/Digital Offer Making/docs/Clearing_Test_Suites.md`

Data import support (does not copy JSON):
- `uop-dom-2026/lib/tasks/lowest_tariff_import.rake` reads `../Projects/Digital Offer Making/prototypes/app/src/data/Lowest_Tariff_Link.json`

### Suite 1 (User Types)

Status is Rails-only (not test-executed in this environment):
- Covered: CH-UT-01, CH-UT-02, CH-UT-04, CH-UT-05, CH-UT-07, CH-UT-08, CH-UT-09, CH-UT-13, CH-UT-14
- Partial: CH-UT-03, CH-UT-06, CH-UT-10
- Missing: CH-UT-11, CH-UT-12

### Suite 2 (Outcomes)

Status is Rails-only (not test-executed in this environment):
- Covered: CH-OUT-01..10 (status check core outcomes), CH-OUT-11, CH-OUT-12, CH-OUT-13, CH-OUT-15, CH-OUT-17, CH-OUT-22, CH-OUT-23, CH-OUT-26, CH-OUT-27, CH-OUT-28, CH-OUT-29
- Partial: CH-OUT-14, CH-OUT-20, CH-OUT-21, CH-OUT-24, CH-OUT-25, CH-OUT-30
- Missing: CH-OUT-16, CH-OUT-18, CH-OUT-19

## Immediate Recommendations (Parity)

1. Make Rails course/decision data truly data-driven like the prototype.
   - Run: `rake lowest_tariff:import` (imports/upserts `Course` from the prototype JSON)
2. Wire a Rails-side checklist report to the canonical requirements doc.
   - Run: `rake clearing:test_suites:report`
   - Maintain statuses/evidence in `uop-dom-2026/docs/clearing_test_suites_mapping.yml`

