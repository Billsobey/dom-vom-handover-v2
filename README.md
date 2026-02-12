# DOM/VOM Implementation Handover (v1)

This repository is the handover package for Tom to start production implementation of DOM/VOM without re-discovery.

## Start Here

1. Review full-form implementation context in `docs/decision-context/`.
2. Review requirements and test coverage in `docs/requirements/`.
3. Review meeting summaries in `docs/meeting-context/`.
4. Review data model and API specs in `docs/decision-context/`.
5. Review source reference imports in `docs/reference-imports/`.
6. Review flow diagrams in `docs/diagrams/`.
7. Inspect prototype code snapshots:
- Ruby: `prototype/ruby/`
- TypeScript: `prototype/typescript/`
8. Review the authored handover notes:
- `docs/decision-log.md`
- `docs/integration-options.md`
- `docs/next-spike.md`
9. Use the implementation runbook:
- `docs/TOM_QUICKSTART.md`

## Repository Scope

- Prototype snapshots from existing internal workspaces.
- Decision context to move from prototype to implementation.
- Requirements and test-suite mapping relevant to Clearing 2026.

This is intentionally a handover pack, not a production-ready deployment repository.

## Source Provenance

Artifacts were curated from:
- `uop-dom-2026`
- `Projects/Digital Offer Making/prototypes/app`
- `Projects/Digital Offer Making/docs`
- Daily tracker notes for 2026-02-10 and 2026-02-12

## Recommended Branching

- Keep `main` stable and review-only.
- Use `handover/dom-vom-v1` for the first ingestion PR.
- Follow-up improvements from Bill should be incremental PRs, not bulk re-syncs.

## Deliverable Intent

This pack supports:
- immediate engineering pickup by Tom,
- governance discussion with Rupert/Jason/Clare,
- a controlled path into production implementation.
