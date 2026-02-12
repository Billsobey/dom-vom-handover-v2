# Tom Quickstart (Local Run + First Pass)

Purpose: get both DOM/VOM prototype snapshots running locally in this handover repo, then start implementation planning for CMS pre-prod.

## 1) TypeScript prototype (React)

Path:
- `prototype/typescript`

Commands:
```bash
cd prototype/typescript
npm ci
npm test
npm run build
npm run dev
```

Notes:
- Expected test status: 51 passing tests.
- `npm run dev` serves the DOM/VOM prototype UI.

## 2) Ruby prototype (Rails)

Path:
- `prototype/ruby`

Prerequisites:
- Ruby 3.2.x
- Bundler 4.x

Commands:
```bash
cd prototype/ruby
/opt/homebrew/opt/ruby@3.2/bin/bundle install
/opt/homebrew/opt/ruby@3.2/bin/bundle exec rails db:prepare
/opt/homebrew/opt/ruby@3.2/bin/bundle exec rails runner 'puts "RAILS_OK"'
/opt/homebrew/opt/ruby@3.2/bin/bundle exec rake lowest_tariff:import
/opt/homebrew/opt/ruby@3.2/bin/bundle exec rake clearing:test_suites:report
```

Notes:
- This repo includes the sibling source files used by rake tasks at:
  - `prototype/Projects/Digital Offer Making/docs/Clearing_Test_Suites.md`
  - `prototype/Projects/Digital Offer Making/prototypes/app/src/data/Lowest_Tariff_Link.json`

## 3) First implementation reading order

1. `docs/decision-log.md`
2. `docs/integration-options.md`
3. `docs/next-spike.md`
4. `docs/requirements/Clearing_Test_Suites.md`
5. `docs/decision-context/SALESFORCE_COURSE_SYNC_API_SPEC.md`
6. `docs/decision-context/SALESFORCE_COURSE_SYNC_API_SPEC_AMENDMENTS.md`

## 4) Intentionally unresolved for now

These remain open and are not codified in this repo yet:
- final field-level CMS/Salesforce integration contract and error semantics for pre-prod
- auth/secrets ownership, rollback protocol, fallback trigger date, and UAT sign-off criteria
