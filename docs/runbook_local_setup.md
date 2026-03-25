# Local Setup Runbook (Zip Consumer)

This runbook is for developers importing `dom-vom-handover` into their own repo/workstation.

## 1) Prerequisites

- Ruby `3.2.x`
- Bundler
- SQLite3 (CLI and dev headers)
- Node.js `18+`

## 2) App root

From the unpacked handover package:

```bash
cd prototype/ruby
```

## 3) Install gems

```bash
bin/bundle install
```

Note: gems are intentionally **not vendored** in this handover package.

## 4) Initialize database

```bash
bin/rails db:create
bin/rails db:migrate
bin/rails db:seed
```

## 5) Run app

```bash
bin/dev -b 127.0.0.1 -p 3000
```

Open: `http://localhost:3000`

## 6) Optional: run tests

```bash
bin/rails test
```

## 7) Optional: import latest tariff reference dataset

If needed in your environment:

```bash
bin/rails lowest_tariff:import
```

The import task resolves source JSON in this order:
1. `../../docs/reference-imports/Lowest_Tariff_Link.json`
2. `../docs/reference-imports/Lowest_Tariff_Link.json`
3. legacy BillOS paths (for backwards compatibility)

## 8) Acceptance references

- Requirements baseline: `docs/requirements/Clearing_Test_Suites.md`
- Mapping state: `docs/requirements/clearing_test_suites_mapping.yml`
- Rails coverage summary: `docs/requirements/Clearing_Test_Suites_Rails_Report_2026-03-25.md`
- Screen behavior references: `prototype/ruby/VIEWS_README.md`, `docs/diagrams/user_journey_diagram.md`, `docs/diagrams/app_flow_diagram.md`

## 9) Validate package integrity (optional but recommended)

From package root:

```bash
./scripts/validate_handover_package.sh
```
