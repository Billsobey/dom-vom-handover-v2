# Ruby Prototype Snapshot (Rails Baseline v2)

This directory is a synchronized handover snapshot of the latest `uop-dom-2026` Rails app.

## Snapshot Metadata

- Source: `/Users/billsobey/BillOS/uop-dom-2026`
- Sync date: 2026-03-25
- Sync method: `rsync -a --delete` from source app
- Exclusions applied during sync:
  - `.git/`
  - `.bundle/`
  - `log/`
  - `tmp/`
  - `storage/`
  - `vendor/bundle/`
- Removed post-sync for safe handover:
  - `config/master.key`
  - `config/credentials.yml.enc`
  - `config/credentials.yml.enc.backup`
  - `db/development.sqlite3`
  - `server.log`

## Included for Engineering Ingestion

- Rails app code (`app/`, `config/`, `lib/`, `db/`, `test/`)
- API controllers and decision/enquiry service boundaries
- Current integration tests and model constraints
- Supporting docs from the source app `docs/`

## Intended Usage

- Treat this as a handover baseline to transplant into your destination repo.
- Use with `docs/requirements/Clearing_Test_Suites.md` for acceptance and traceability.
- Do not treat this folder as the production deployment origin.

## Quick Local Boot

```bash
bin/bundle install
bin/rails db:create db:migrate db:seed
bin/dev -b 127.0.0.1 -p 3000
```

See `../../docs/runbook_local_setup.md` for full setup and acceptance references.
