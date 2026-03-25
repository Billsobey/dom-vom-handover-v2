# DOM/VOM Implementation Handover (v2 - Rails Aligned)

This project hub is a production-handover pack for engineering teams implementing DOM/VOM from the latest Rails baseline.

## Status

| Phase | Started | Target | Notes |
|-------|---------|--------|-------|
| Discovery | 2026-02-10 | 2026-02-28 | Legacy script and integration context collated |
| Implementation baseline refresh | 2026-03-25 | 2026-03-25 | `prototype/ruby` refreshed from latest `uop-dom-2026` |
| Handover packaging | 2026-03-25 | 2026-03-26 | Requirements expanded for acceptance and zip delivery |

## Start Here

1. Requirements and acceptance baseline:
- `docs/requirements/Clearing_Test_Suites.md`
- `docs/requirements/clearing_test_suites_mapping.yml`
- `docs/requirements/Clearing_Test_Suites_Rails_Report_2026-03-25.md`

2. Latest Rails implementation snapshot:
- `prototype/ruby/`
- `prototype/ruby/README.md`
- `docs/runbook_local_setup.md`

3. Flow diagrams and journey references:
- `docs/diagrams/app_flow_diagram.md`
- `docs/diagrams/user_journey_diagram.md`
- `prototype/ruby/VIEWS_README.md`

4. Integration and decision context:
- `docs/decision-context/`
- `docs/decision-log.md`
- `docs/integration-options.md`

## Repository Scope

- Stable handover documentation for DOM/VOM behavior, gaps, and acceptance criteria.
- Rails app snapshot aligned to current implementation (`uop-dom-2026`) for engineering ingestion.
- Reference imports preserved for auditability and script lineage.

## What Changed in v2

- `Clearing_Test_Suites.md` expanded significantly with new IDs while preserving existing ID continuity.
- Requirements now include modern Rails branches (entry requirements gate, no-vacancies, foundation routes, verification modes, multi-application status logic).
- `prototype/ruby` is now a current app snapshot rather than a narrow partial export.
- Packaging automation added for reproducible zip delivery.

## Packaging for Developers

Run from `Projects/dom-vom-handover`:

```bash
./scripts/build_handover_zip.sh
```

This writes a timestamped archive to:

```text
Projects/dom-vom-handover/release/
```

## Running Locally (Zip Consumer)

After unzip:

```bash
./scripts/bootstrap_ruby_local.sh
cd prototype/ruby && bin/dev -b 127.0.0.1 -p 3000
```

Full setup and acceptance references:
- `docs/runbook_local_setup.md`

## Package Validation

Run this after unzip or before publishing a new zip:

```bash
./scripts/validate_handover_package.sh
```

## Recommended Git Flow

```bash
git add Projects/dom-vom-handover
git commit -m "DOM/VOM handover v2: rails snapshot + expanded test suites"
git push
```

## Source Provenance

Primary upstreams used in this hub:
- `uop-dom-2026`
- `Projects/Digital Offer Making/docs`
- `Projects/Digital Offer Making/prototypes/app`
- `Daily tracker` decision/support documents
