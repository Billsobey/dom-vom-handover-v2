# DOM/VOM Implementation Handover (v1)

This repository is the handover package for Tom to start production implementation of DOM/VOM without re-discovery.

## Start Here

1. Read `docs/decision-log.md` for implementation choices, risks, and fallback.
2. Read `docs/integration-options.md` for Option A/B/Fallback and ownership.
3. Review requirements in `docs/requirements/README.md`.
4. Review flows in `docs/diagrams/`.
5. Inspect prototype code snapshots:
- Ruby: `prototype/ruby/`
- TypeScript: `prototype/typescript/`
6. Execute immediate technical spike in `docs/next-spike.md`.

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
