# Clearing Test Suites - Rails Coverage Report (Handover v2)

Date: 2026-03-25

## Scope

This report aligns the latest Rails snapshot in `prototype/ruby` against the expanded requirement IDs in `docs/requirements/Clearing_Test_Suites.md`.

## ID Inventory

- Total requirement IDs (`CH-UT`, `CH-OUT`, `CH-REQ`, `CH-REV`): **125**
- IDs currently mapped in `clearing_test_suites_mapping.yml` (`CH-UT` + `CH-OUT`): **67**

## Mapping Summary (Current)

- Covered: **53**
- Partial: **10**
- Missing: **4**

## Known Gaps Still Explicitly Open

1. `CH-UT-11`: specialist conditional-document handling beyond generic pathways.
2. `CH-UT-12`: accommodation callback persistence not yet modelled.
3. `CH-OUT-18`: `academic_call_required` is stored but not routed as dedicated UI state.
4. `CH-OUT-19`: accommodation callback capture/select path missing in persistence layer.

## Notable Improvements Captured in v2 Requirements

- Verification branches with no-UCAS journey support (`CH-UT-15` to `CH-UT-18`).
- No-vacancies and rejected-course restrictions (`CH-UT-20` to `CH-UT-22`).
- Extended outcome states for downsell/related-foundation/alternative-foundation/upsell (`CH-OUT-31` to `CH-OUT-40`).
- Rails-specific acceptance requirements for screen IDs, intake-state constraints, normalization, and packaging (`CH-REQ-22` onward).

## Recommendation for Next Pass

- Add explicit mapping entries for `CH-REQ-*` and `CH-REV-*` to make full-suite reporting machine-readable.
- Add targeted integration tests for currently partial/missing `CH-UT` and `CH-OUT` IDs.
