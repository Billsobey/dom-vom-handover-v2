# Immediate Next Technical Spike (Post v2 Handover)

Title: Close remaining partial/missing acceptance IDs before production ingestion

## Spike Goals

1. Implement accommodation callback capture and persistence (`CH-UT-12`, `CH-OUT-19`).
2. Add explicit `academic_call_required` branch in outcome and VOM script (`CH-OUT-18`).
3. Strengthen Salesforce write-path semantics for enquiry update-vs-create behavior (`CH-OUT-20`).
4. Add mapping coverage for `CH-REQ-*` and `CH-REV-*` IDs so reporting includes full suite.

## Proposed Inputs

- `docs/requirements/Clearing_Test_Suites.md`
- `docs/requirements/clearing_test_suites_mapping.yml`
- `prototype/ruby/test/integration/*`
- `prototype/ruby/app/services/salesforce_service.rb`
- `prototype/ruby/app/controllers/clearing_controller.rb`

## Deliverables

- Updated mapping with resolved gaps.
- Green tests for new/changed behavior.
- Updated Rails coverage report.
- Pull request notes mapping changed code to requirement IDs.
